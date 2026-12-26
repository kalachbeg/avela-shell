import QtQuick
import QtQuick.Shapes
// An open ring with a sign in the middle, for the widgets with numbers.
Item {
    id: ring
    property real value: 0      // percent
    property color ink: Theme.ink
    property color tint: Theme.accent
    property real thick: Math.max(5, width * .1)
    property real shown: Math.max(0, Math.min(100, value))
    default property alias content: middle.data
    height: width
    Behavior on shown { Glide { duration: Theme.slow } }
    component Arc: ShapePath {
        property real turn: 360
        fillColor: "transparent"; strokeWidth: ring.thick; capStyle: ShapePath.RoundCap
        PathAngleArc { centerX: ring.width / 2; centerY: ring.width / 2; radiusX: (ring.width - ring.thick) / 2; radiusY: radiusX; startAngle: -90; sweepAngle: turn }
    }
    Shape {
        anchors.fill: parent; preferredRendererType: Shape.CurveRenderer
        Arc { strokeColor: Qt.alpha(ring.ink, .13) }
        Arc { turn: 3.6 * ring.shown; strokeColor: ring.shown > .4 ? ring.tint : "transparent" }
    }
    Item { id: middle; anchors.fill: parent }
}
