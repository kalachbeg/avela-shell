.pragma library
// Numbers from 0 to 59 in words, for the clock that writes the time out. A new language is a new entry.
const small = {
    da: ["nul", "et", "to", "tre", "fire", "fem", "seks", "syv", "otte", "ni", "ti", "elleve", "tolv", "tretten", "fjorten", "femten", "seksten", "sytten", "atten", "nitten"],
    tr: ["sıfır", "bir", "iki", "üç", "dört", "beş", "altı", "yedi", "sekiz", "dokuz"],
    en: ["zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven", "twelve", "thirteen", "fourteen", "fifteen", "sixteen", "seventeen", "eighteen", "nineteen"]
}
const tens = { da: ["", "", "tyve", "tredive", "fyrre", "halvtreds"], tr: ["", "on", "yirmi", "otuz", "kırk", "elli"], en: ["", "", "twenty", "thirty", "forty", "fifty"] }
function number(n, k) {
    const s = small[k], t = tens[k]
    if (n < s.length) return s[n]
    const a = Math.floor(n / 10), b = n % 10
    return !b ? t[a] : k === "da" ? (b === 1 ? "en" : s[b]) + "og" + t[a] : t[a] + (k === "tr" ? " " : "-") + s[b]
}
// two lines: the hour, and the minutes
function time(h, m, name, twelve) {
    const k = small[name.slice(0, 2)] ? name.slice(0, 2) : "en", hour = twelve ? h % 12 || 12 : h || 12
    return [number(hour, k), m === 0 ? { da: "præcis", tr: "tam", en: "o’clock" }[k] : m < 10 ? { da: "nul ", tr: "sıfır ", en: "oh " }[k] + number(m, k) : number(m, k)]
}
