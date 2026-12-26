import QtQuick
import QtQuick.Window

// One of the little figures of the terminal, drawn as the terminal draws it.
Canvas {
    id: fig
    property string name: Pets.figure
    property bool large: false
    property bool moving: false
    property bool asleep: false
    property string font: "monospace"
    readonly property var it: Pets.drawn[name]?.[large ? "large" : "small"] ?? null
    readonly property real dots: Screen.devicePixelRatio
    readonly property real unit: it ? Math.max(1, Math.floor(Math.min(width / it.w, height / it.h / 2) * dots)) / dots : 1      // whole points, so that no seams show
    property int at: 0
    readonly property var acts: it?.[asleep ? "night" : "long"] ?? []
    readonly property bool live: moving && visible && acts.length > 1 && Theme.settle > 0
    readonly property string pose: live ? acts[at % acts.length][0] : asleep && it?.pics.sleep ? "sleep" : "still"
    implicitWidth: (it?.w ?? 16) * 4; implicitHeight: (it?.h ?? 8) * 8
    onItChanged: requestPaint()
    onPoseChanged: requestPaint()
    onUnitChanged: requestPaint()
    Timer { interval: fig.acts[fig.at % fig.acts.length]?.[1] ?? 1000; running: fig.live; repeat: true; onTriggered: fig.at++ }
    onPaint: {
        const c = getContext("2d"); c.reset(); const p = it?.pics[pose]; if (!p) return
        const u = unit, left = Math.round((width - it.w * u) / 2 * dots) / dots, top = Math.round((height - it.h * u * 2) / 2 * dots) / dots
        if (it.kind === "points") {
            p.forEach((row, y) => { for (let x = 0, e; x < row.length; x = e) { for (e = x + 1; row[e] === row[x]; e++); if (it.colours[row[x]]) { c.fillStyle = it.colours[row[x]]; c.fillRect(left + x * u, top + y * u, (e - x) * u, u) } } })
        } else {
            c.font = `bold ${Math.max(5, Math.floor(u * 1.55))}px "${font}"`; c.textBaseline = "middle"; c.textAlign = "center"
            p[0].forEach((row, y) => { for (let x = 0; x < row.length; x++) if (row[x] !== " ") { c.fillStyle = it.colours[p[1][y][x]] ?? it.colours.a; c.fillText(row[x], left + (x + .5) * u, top + (2 * y + 1) * u) } })
        }
    }
}
