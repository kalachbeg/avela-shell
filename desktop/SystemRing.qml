import QtQuick
import QtQuick.Shapes

// A round gauge with the number in the middle and its name underneath.
MouseArea {
    id: ring
    property string title
    property string sub
    property real value: -1      // in percent; below zero: not known yet
    property bool hot: false
    readonly property bool warm: hot || value > 85
    readonly property color tint: warm ? "#ff8a7a" : Theme.accent
    property real shown: Math.max(0, Math.min(100, value))
    Behavior on shown { NumberAnimation { duration: 600; easing.type: Easing.OutCubic } }
    implicitHeight: 134; hoverEnabled: true; activeFocusOnTab: true
    Accessible.role: Accessible.Button; Accessible.name: title + ", " + number.text + (sub ? ", " + sub : ""); Accessible.onPressAction: clicked(null)
    Keys.onSpacePressed: clicked(null); Keys.onReturnPressed: clicked(null)

    component Arc: ShapePath {
        property real turn: 360
        fillColor: "transparent"; strokeWidth: 7; capStyle: ShapePath.RoundCap
        PathAngleArc { centerX: 35; centerY: 35; radiusX: 31; radiusY: 31; startAngle: -90; sweepAngle: turn }
    }
    Rectangle { anchors.fill: parent; radius: 18; color: Qt.alpha(Theme.ink, ring.containsMouse ? .1 : .06); border { width: ring.activeFocus ? 1 : 0; color: Qt.alpha(Theme.accent, .6) } Behavior on color { ColorAnimation { duration: 120 } } }
    Item {
        id: dial; anchors.horizontalCenter: parent.horizontalCenter; y: 13; width: 70; height: 70
        Shape {
            anchors.fill: parent; preferredRendererType: Shape.CurveRenderer
            Arc { strokeColor: Qt.alpha(Theme.ink, .1) }
            Arc { turn: 3.6 * ring.shown; strokeColor: ring.shown > .4 ? ring.tint : "transparent" }
        }
        Text {
            id: number; anchors.centerIn: parent; color: ring.warm ? ring.tint : Theme.ink; font.pixelSize: 17; font.weight: Font.DemiBold; font.features: { "tnum": 1 }
            text: ring.value < 0 ? "–" : Math.round(ring.value) + "%"
        }
    }
    Text { id: name; anchors { top: dial.bottom; topMargin: 7; left: parent.left; right: parent.right; margins: 6 } horizontalAlignment: Text.AlignHCenter; text: ring.title; color: Theme.ink; font.pixelSize: 12; font.weight: Font.DemiBold; elide: Text.ElideRight }
    Text { anchors { top: name.bottom; left: parent.left; right: parent.right; leftMargin: 6; rightMargin: 6 } horizontalAlignment: Text.AlignHCenter; text: ring.sub; color: ring.hot ? ring.tint : Theme.dim; font.pixelSize: 11; elide: Text.ElideRight; font.features: { "tnum": 1 } }
}
