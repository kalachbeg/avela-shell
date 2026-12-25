import QtQuick
import Quickshell.Widgets

// The mascot in a round frame. She fades softly from one mood to the next.
Item {
    id: face
    property string mood: "calm"
    property bool awake: false
    implicitWidth: 86; implicitHeight: 86
    onMoodChanged: if (awake && !Mascot.still) nod.restart()
    Rectangle { anchors.fill: parent; radius: width / 2; color: "transparent"; border { width: 2; color: ["hot", "low"].includes(face.mood) ? "#ff8a7a" : Theme.accent } opacity: ["calm", "asleep"].includes(face.mood) ? .55 : 1; Behavior on opacity { NumberAnimation { duration: 500 } } }
    ClippingRectangle {
        anchors { fill: parent; margins: 5 } radius: width / 2; color: Qt.alpha(Theme.accent, .16)
        MascotFigure { anchors.fill: parent; mood: face.mood; awake: face.awake }
    }
    Rectangle {      // the battery is nearly empty
        visible: face.mood === "low"; anchors { right: parent.right; bottom: parent.bottom } width: 28; height: 28; radius: 14; color: Theme.base; border { width: 2; color: "#ff8a7a" }
        Icon { anchors.centerIn: parent; implicitSize: 16; name: Mascot.battery?.iconName ?? ""; fallback: "battery-low" }
    }
    SequentialAnimation { id: nod; NumberAnimation { target: face; property: "scale"; to: 1.05; duration: 220; easing.type: Easing.OutCubic } NumberAnimation { target: face; property: "scale"; to: 1; duration: 360; easing.type: Easing.OutCubic } }
}
