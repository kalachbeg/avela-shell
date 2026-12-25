import QtQuick
import Quickshell.Widgets

// The round picture at the top. It fades softly from one mood to the next.
Item {
    id: face
    property string mood: "calm"
    property bool awake: false      // pictures are read the first time they are needed
    implicitWidth: 86; implicitHeight: 86
    onMoodChanged: if (awake) nod.restart()
    Rectangle { anchors.fill: parent; radius: width / 2; color: "transparent"; border { width: 2; color: face.mood === "hot" ? "#ff8a7a" : Theme.accent } opacity: face.mood === "calm" ? .55 : 1; Behavior on opacity { NumberAnimation { duration: 500 } } }
    ClippingRectangle {
        anchors { fill: parent; margins: 5 } radius: width / 2; color: Qt.alpha(Theme.accent, .16)
        Repeater {
            // the face and the avocado beside it: left, top and size of the square
            model: [["calm", 120, 30, 740], ["busy", 150, 0, 790], ["hot", 60, 20, 880]]
            Image {
                required property var modelData
                readonly property bool on: face.mood === modelData[0]
                property bool used: false
                onOnChanged: if (on && face.awake) used = true
                Connections { target: face; function onAwakeChanged() { if (face.awake && on) used = true } }
                anchors.fill: parent; asynchronous: true; mipmap: true; smooth: true
                source: used ? "file://" + Prefs.folder + "/assets/mascot/" + modelData[0] + ".png" : ""
                sourceClipRect: Qt.rect(modelData[1], modelData[2], modelData[3], modelData[3])
                opacity: on ? 1 : 0; visible: opacity > 0
                Behavior on opacity { NumberAnimation { duration: 700; easing.type: Easing.InOutSine } }
            }
        }
    }
    SequentialAnimation { id: nod; NumberAnimation { target: face; property: "scale"; to: 1.05; duration: 220; easing.type: Easing.OutCubic } NumberAnimation { target: face; property: "scale"; to: 1; duration: 360; easing.type: Easing.OutCubic } }
}
