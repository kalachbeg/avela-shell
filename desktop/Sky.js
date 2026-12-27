.pragma library
// Where sun and moon are, calculated here: good to about a minute for the sun and an hour for the moon.
const R = Math.PI / 180
function days(t) { return t / 864e5 + 2440587.5 - 2451545 }      // since noon of 1 January 2000
function sun(d) {
    const m = R * (357.5291 + .98560028 * d), l = m + R * (1.9148 * Math.sin(m) + .02 * Math.sin(2 * m) + .0003 * Math.sin(3 * m)) + R * 282.9372, e = R * 23.4397
    return { m: m, l: l, up: Math.asin(Math.sin(l) * Math.sin(e)), across: Math.atan2(Math.sin(l) * Math.cos(e), Math.cos(l)) }
}
// how high the sun stands, in degrees
function height(t, lat, lon) { const d = days(t), s = sun(d), h = R * (280.16 + 360.9856235 * d + lon) - s.across; return Math.asin(Math.sin(R * lat) * Math.sin(s.up) + Math.cos(R * lat) * Math.cos(s.up) * Math.cos(h)) / R }
// { rise, noon, set } of the day in milliseconds; rise and set are null when it stays up ("all") or down ("none")
function day(noon, lat, lon) {
    const n = Math.round(days(noon) - .0009 + lon / 360), a = n + .0009 - lon / 360, s = sun(a), at = v => (v + 2451545 - 2440587.5) * 864e5
    const mid = a + .0053 * Math.sin(s.m) - .0069 * Math.sin(2 * s.l), c = (Math.sin(R * -.833) - Math.sin(R * lat) * Math.sin(s.up)) / (Math.cos(R * lat) * Math.cos(s.up))
    if (c > 1 || c < -1) return { rise: null, noon: at(mid), set: null, long: c > 1 ? 0 : 1440 }
    const h = Math.acos(c) / (2 * Math.PI); return { rise: at(mid - h), noon: at(mid), set: at(mid + h), long: Math.round(2 * h * 1440) }
}
// how far the moon is on its way round: 0 new, 90 first quarter, 180 full
function moon(t) {
    const d = days(t), s = v => Math.sin(R * v), D = 297.8502 + 12.19074912 * d, M = 357.5291 + .98560028 * d, N = 134.9634 + 13.06499295 * d
    return ((D + 6.289 * s(N) - 2.1 * s(M) + 1.274 * s(2 * D - N) + .658 * s(2 * D) + .214 * s(2 * N) + .11 * s(D)) % 360 + 360) % 360
}
function light(e) { return (1 - Math.cos(R * e)) / 2 }
function phase(e) { return e < 7 || e > 353 ? "New moon" : e < 83 ? "Waxing crescent" : e < 97 ? "First quarter" : e < 173 ? "Waxing gibbous" : e < 187 ? "Full moon" : e < 263 ? "Waning gibbous" : e < 277 ? "Last quarter" : "Waning crescent" }
// the first moment after t when it is full
function full(t) { let a = t + (((180 - moon(t)) % 360 + 360) % 360) / 12.19075 * 864e5; for (let i = 0; i < 5; i++) a += ((180 - moon(a) + 540) % 360 - 180) / 12.19075 * 864e5; return a > t ? a : a + 29.53 * 864e5 }
// the lit part of a disc of this radius, as the path of an SVG
function shape(e, r) {
    const c = Math.cos(R * e), w = Math.max(.01, Math.abs(c) * r), grows = e < 180, first = grows ? 1 : 0
    return `M${r} 0A${r} ${r} 0 0 ${first} ${r} ${2 * r}A${w} ${r} 0 0 ${c > 0 ? 1 - first : first} ${r} 0Z`
}
