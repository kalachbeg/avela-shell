pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// How light the wallpaper is, place by place, for what stands on it without a plate. The picture is measured once in 64 by 36 patches, by magick, and again when it changes.
Singleton {
    id: root
    property bool wanted: false      // somebody asked
    property var patches: []         // light of each, linear, 0 to 1
    readonly property int across: 64
    readonly property int down: 36
    readonly property string file: Picture.file
    onFileChanged: if (wanted) soon.restart()
    onWantedChanged: if (wanted) soon.restart()
    Timer { id: soon; interval: 60; onTriggered: { if (run.running) { run.again = true; return } run.exec(["sh", "-c", 'exec env LC_ALL=C.UTF-8 magick -limit thread 2 -define jpeg:size=512x512 "-[0]" -resize "64x36^" -gravity center -extent 64x36 -colorspace gray -depth 8 -compress none pgm:- < "$1"', "sh", root.file]) } }
    Process {
        id: run; property bool again: false
        stdout: StdioCollector { onStreamFinished: { const n = text.replace(/#.*\n/g, "").trim().split(/\s+/).slice(4).map(Number); if (n.length === root.across * root.down) root.patches = n.map(v => Math.pow(v / 255, 2.2)) } }
        onExited: if (again) { again = false; soon.restart() }
    }
    // under a rectangle of a screen: { light: the mean, low and high: nearly the darkest and the lightest }; null while nothing is known
    function under(r, w, h) {
        if (!patches.length || !w || !h || !(r.width > 0)) return null
        const at = (v, all, n) => Math.max(0, Math.min(n - 1, Math.floor(v / all * n))), l = []
        for (let y = at(r.y, h, down); y <= at(r.y + r.height - 1, h, down); y++) for (let x = at(r.x, w, across); x <= at(r.x + r.width - 1, w, across); x++) l.push(patches[y * across + x])
        l.sort((a, b) => a - b); return { light: l.reduce((a, b) => a + b, 0) / l.length, low: l[Math.floor(l.length * .1)], high: l[Math.floor((l.length - 1) * .9)] }
    }

    readonly property var all: under(Qt.rect(0, 0, 1, 1), 1, 1)

    // ---- what can be read on it: the light and the dark end of the theme, whichever is further away, and how much it needs a shadow in the colour of the other
    readonly property var mat: Theme.material
    readonly property bool lightInk: mat.light(Theme.ink) >= mat.light(Theme.base)
    readonly property color pale: lightInk ? Theme.ink : Theme.base
    readonly property color deep: lightInk ? Theme.base : Theme.ink
    function apart(a, b) { return (Math.max(a, b) + .05) / (Math.min(a, b) + .05) }
    // a colour, the accent when none is given, as it can still be read there
    function tint(g, from) { const a = from ?? Theme.accent; let c = a, n = 0; const l = mat.light(g.back); while (n < .9 && apart(mat.light(c), l) < 5) { n += .1; c = mat.mix(a, g.ink, n) } return c }
    function ink(g) {
        if (!g) return { ink: pale, back: deep, need: .6 }
        const p = mat.light(pale), d = mat.light(deep), up = Math.min(apart(p, g.high), apart(p, g.light) * .8), dn = Math.min(apart(d, g.low), apart(d, g.light) * .8), light = up * 1.35 >= dn      // light letters with a shadow look calmer, so they win when it is close
        return { ink: light ? pale : deep, back: light ? deep : pale, need: Math.max(.25, Math.min(1, (6.5 - (light ? up : dn)) / 4)) }
    }
}
