import QtQuick
import QtQuick.Shapes

// Numerals of our own for the large clocks: one line of even thickness with round ends, so they go from a hair to very bold. "weight" is the line as a share of the height.
Row {
    id: it
    property string text
    property real size: 100        // height, with the line
    property real weight: .1
    property color color: Theme.ink
    // width and the middle of the line, 100 high
    readonly property var forms: ({
        "0": [62, "M31 0C49 0 62 15 62 50C62 85 49 100 31 100C13 100 0 85 0 50C0 15 13 0 31 0Z"],
        "1": [25, "M0 20L25 0L25 100"],
        "2": [58, "M2 27C2 10 14 0 30 0C46 0 57 11 57 26C57 38 50 47 40 57L0 100L58 100"],
        "3": [58, "M3 16C9 5 18 0 29 0C45 0 56 10 56 24C56 38 45 47 29 47L22 47M29 47C46 47 58 57 58 73C58 89 46 100 29 100C15 100 5 94 0 83"],
        "4": [66, "M48 100L48 0L0 70L66 70"],
        "5": [58, "M53 0L10 0L5 45C12 38 20 35 30 35C47 35 58 48 58 67C58 87 46 100 28 100C15 100 6 95 0 85"],
        "6": [60, "M44 0C20 14 0 40 0 68C0 88 12 100 30 100C48 100 60 87 60 69C60 51 48 39 31 39C14 39 0 51 0 68"],
        "7": [56, "M0 0L56 0L18 100"],
        "8": [60, "M30 47C15 47 4 38 4 24C4 9 15 0 30 0C45 0 56 9 56 24C56 38 45 47 30 47C13 47 0 57 0 73C0 90 13 100 30 100C47 100 60 90 60 73C60 57 47 47 30 47Z"],
        "9": [60, "M16 100C40 86 60 60 60 32C60 12 48 0 30 0C12 0 0 13 0 31C0 49 12 61 29 61C46 61 60 49 60 32"]
    })
    readonly property real k: size * (1 - weight) / 100
    spacing: size * (.115 + weight * .55)
    leftPadding: size * weight / 2; rightPadding: leftPadding; topPadding: leftPadding; bottomPadding: leftPadding
    Repeater {
        model: it.text.length
        Loader {
            required property int index
            readonly property string sign: it.text[index] ?? "0"
            sourceComponent: ":.".includes(sign) ? dots : one
        }
    }
    Component { id: one; Shape {
        id: shape
        readonly property var form: it.forms[parent?.sign] ?? it.forms["0"]
        width: form[0] * it.k; height: 100 * it.k; preferredRendererType: Shape.CurveRenderer
        ShapePath { strokeColor: it.color; strokeWidth: it.size * it.weight; fillColor: "transparent"; capStyle: ShapePath.RoundCap; joinStyle: ShapePath.RoundJoin; scale: Qt.size(it.k, it.k); PathSvg { path: shape.form[1] } }
    } }
    component Dot: Rectangle { width: it.size * Math.max(it.weight * 1.15, .045); height: width; radius: width / 2; x: (1 - width) / 2; color: it.color }
    Component { id: dots; Item {
        id: two
        readonly property bool colon: parent?.sign === ":"
        height: 100 * it.k; width: 1
        Dot { visible: two.colon; y: 32 * it.k - height / 2 }
        Dot { y: (two.colon ? 73 : 100) * it.k - height / 2 }
    } }
}
