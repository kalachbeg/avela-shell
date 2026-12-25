import QtQuick
import QtQuick.Shapes
// The time that is over as a ring, with the avocado that ripens in the middle.
Item {
    id: dial
    property real thick: 7
    implicitWidth: 70; implicitHeight: width
    component Arc: ShapePath {
        property real turn: 360
        fillColor: "transparent"; strokeWidth: dial.thick; capStyle: ShapePath.RoundCap
        PathAngleArc { centerX: dial.width / 2; centerY: dial.height / 2; radiusX: (dial.width - dial.thick) / 2; radiusY: radiusX; startAngle: -90; sweepAngle: turn }
    }
    Shape {
        anchors.fill: parent; preferredRendererType: Shape.CurveRenderer
        Arc { strokeColor: Qt.alpha(Theme.ink, .14) }
        Arc { turn: 360 * Focus.done; strokeColor: Focus.done > .003 ? Focus.quiet ? Theme.accent : Theme.soft : "transparent" }
    }
    Avocado { anchors.centerIn: parent; width: dial.width - dial.thick * 2 - dial.width * .1; ripe: Focus.quiet ? Focus.done : 1; sleeping: Focus.quiet }
}
