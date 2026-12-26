pragma Singleton
import QtQuick
import Quickshell

// What shows through at a place on the screen: the spot of the wallpaper there that makes text hardest to read. Of a window nobody knows what is in it, so it is the worst there can be.
Singleton {
    id: root
    property var maps: ({})      // of each screen: { wide, high, spots: [colour, row by row], soft: [the same, blurred] }, see Sample.qml
    function keep(screen, map) { maps = Object.assign({}, maps, { [screen.name]: map }) }
    readonly property bool known: Object.keys(maps).length > 0
    // of the whole wallpaper, for windows that can be anywhere; a single lamp in a dark street does not count
    readonly property color hardest: known ? Object.values(maps).map(m => { const l = m.soft.map(c => [Theme.material.light(c), c]).sort((a, b) => Theme.material.night ? b[0] - a[0] : a[0] - b[0]); return l[Math.floor(l.length * .08)][1] }).reduce(harder) : Theme.material.worst
    // these show their own surface and text in our colours, never a page or a picture
    readonly property var ours: /^(org\.kde\.(dolphin|konsole|yakuake|kate|kwrite|ark|kcalc|discover|plasma-systemmonitor|systemsettings)|systemsettings|avela-settings)$/
    function harder(a, b) { const m = Theme.material; return (m.light(a) > m.light(b)) === m.night ? a : b }
    function at(screen, x, y, w, h) {
        const m = maps[screen?.name], worst = Theme.material.worst
        const over = Windows.below(screen, x, y, w, h)
        if (!m || over.some(o => !ours.test(o.it.appId))) return worst
        if (Live.film) return Theme.material.mix(m.spots.reduce(harder), worst, .25)      // only one picture of it is known
        const sx = m.wide / screen.width, sy = m.high / screen.height, edge = (v, most) => Math.max(0, Math.min(most - 1, v))
        const l = edge(Math.floor(x * sx) - 1, m.wide), r = edge(Math.floor((x + w) * sx) + 1, m.wide), t = edge(Math.floor(y * sy) - 1, m.high), b = edge(Math.floor((y + h) * sy) + 1, m.high)      // the blur carries colours in from around
        let c = over.length ? Theme.material.mix(Theme.base, Theme.ink, .35) : null
        for (let j = t; j <= b; j++) for (let i = l; i <= r; i++) { const s = (Theme.material.kind === "clear" ? m.spots : m.soft)[j * m.wide + i]; c = c ? harder(c, s) : s }
        return c ?? worst
    }
}
