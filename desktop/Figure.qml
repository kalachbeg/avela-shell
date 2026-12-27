import QtQuick

// Large numerals or letters in any lettering, cut to their real height: "size" is how high a numeral stands, and nothing hangs above or below it, so that two of them can be set exactly.
// "steady": as wide as with zeros, so that a clock does not wander from minute to minute.
Item {
    id: it
    property string text
    property real size: 100
    property string family: Qt.application.font.family
    property int weight: Font.Medium
    readonly property var axes: { const f = Faces.all.find(f => f.file && Faces.there[f.id]?.font.family === family); return f ? Faces.axes(f.id, weight) : ({}) }
    property bool italic: false
    property real spacing: 0           // between the letters, as a share of the size
    property bool steady: false
    property color color: Theme.ink
    readonly property real px: size * 200 / Math.max(1, -one.tightBoundingRect.y)
    TextMetrics { id: one; text: "0"; font { family: it.family; weight: it.weight; italic: it.italic; pixelSize: 200; variableAxes: it.axes } }
    TextMetrics { id: most; text: it.steady ? it.text.replace(/\d/g, "0") : ""; font: words.font }
    implicitHeight: size; implicitWidth: steady ? Math.max(most.advanceWidth, words.implicitWidth) : words.implicitWidth
    Text {
        id: words; text: it.text; textFormat: Text.PlainText; color: it.color; renderType: Text.CurveRendering; x: it.steady ? (it.width - width) / 2 : 0; y: it.size - baselineOffset
        font { family: it.family; weight: it.weight; italic: it.italic; pixelSize: Math.max(1, it.px); letterSpacing: it.spacing * it.size; variableAxes: it.axes; features: it.steady ? ({ "tnum": 1, "lnum": 1 }) : ({ "lnum": 1 }) }
    }
}
