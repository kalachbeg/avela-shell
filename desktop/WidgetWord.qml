import QtQuick

// One line in large letters, placed by what can be seen of it: the letters themselves are "tall" high and begin at the very edge, whatever font it is. It gets smaller when it would be wider than "most".
Item {
    id: it
    property string text
    property string family
    property int weight: Font.Normal
    property bool italic: false
    property color color: Theme.ink
    property real tall: 40
    property real most: 1e5
    property string like: /^[\d:.,%°+\-– ]+$/.test(text) ? "0" : "H"      // what the height is measured with, so that it is the same for every text
    property real tight: -.02         // between the letters, as a share of the size
    readonly property var axes: /Serif/.test(family) ? ({}) : { wght: weight, ROND: 100 }      // the others hold every weight in one file and only listen to this
    readonly property real small: Math.min(tall / Math.max(1, high.tightBoundingRect.height), most / Math.max(1, wide.tightBoundingRect.width)) * 200
    readonly property real k: small / 200
    readonly property real base: high.tightBoundingRect.height * k      // from the top to the line it stands on
    implicitWidth: wide.tightBoundingRect.width * k; implicitHeight: base
    component Measure: TextMetrics { font { family: it.family; weight: it.weight; variableAxes: it.axes; italic: it.italic; pixelSize: 200; letterSpacing: 200 * it.tight; features: ({ "lnum": 1 }) } }
    Measure { id: high; text: it.like }
    Measure { id: wide; text: it.text }
    Text {
        x: -wide.tightBoundingRect.x * it.k; y: it.base - baselineOffset; text: it.text; color: it.color; textFormat: Text.PlainText; renderType: Text.CurveRendering; Accessible.ignored: true
        font { family: it.family; weight: it.weight; variableAxes: it.axes; italic: it.italic; pixelSize: Math.max(1, it.small); letterSpacing: it.small * it.tight; features: ({ "lnum": 1 }) }
    }
}
