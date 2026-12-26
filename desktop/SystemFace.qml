import QtQuick
import Quickshell.Widgets
import "I18n.js" as T

// Your picture in a round frame, or Avela's sign: its ring and its light say how the computer is doing.
Item {
    id: face
    property string mood: "calm"
    property bool awake: false
    readonly property bool own: Mood.photo && SetWho.face !== "" && photo.status !== Image.Error
    readonly property bool red: ["hot", "low"].includes(mood)
    readonly property string title: own ? T.tr("Your picture") : T.tr("The logo of Avela")
    implicitWidth: 86; implicitHeight: 86
    onMoodChanged: if (awake && !Mood.still) nod.restart()
    property bool counted: false
    function count() { const on = awake && visible; if (on !== counted) { counted = on; Mood.eyes += on ? 1 : -1 } }
    onAwakeChanged: count()
    onVisibleChanged: count()
    Component.onCompleted: count()
    Component.onDestruction: if (counted) Mood.eyes--
    Rectangle { anchors.fill: parent; radius: width / 2; color: "transparent"; border { width: 2; color: face.red ? Theme.bad : Theme.accent } opacity: ["calm", "asleep"].includes(face.mood) ? .55 : 1; Behavior on opacity { NumberAnimation { duration: 500 } } }
    ClippingRectangle {
        anchors { fill: parent; margins: 5 } radius: width / 2; color: Qt.alpha(face.red ? Theme.bad : Theme.accent, .16)
        Image { id: photo; anchors.fill: parent; visible: face.own; source: Mood.photo ? SetWho.face : ""; sourceSize: Qt.size(256, 256); fillMode: Image.PreserveAspectCrop; asynchronous: true; mipmap: true }
        Loader {      // asleep it is dim and still; busy, hot or with music the light comes more often
            anchors.centerIn: parent; active: !face.own
            sourceComponent: Logo {
                width: Math.round(face.width * .56); tone: face.red ? Theme.bad : Theme.accent; awake: face.awake && !Mood.still
                pace: ({ asleep: 0, busy: 2.5, hot: 3.5, happy: 1.8 })[face.mood] ?? 1; opacity: face.mood === "asleep" ? .5 : 1
                Behavior on opacity { NumberAnimation { duration: 700; easing.type: Easing.InOutSine } }
            }
        }
    }
    Rectangle {      // the battery is nearly empty
        visible: face.mood === "low"; anchors { right: parent.right; bottom: parent.bottom } width: 28; height: 28; radius: 14; color: Theme.base; border { width: 2; color: Theme.bad }
        Icon { anchors.centerIn: parent; implicitSize: 16; name: Mood.battery?.iconName ?? ""; fallback: "battery-low" }
    }
    SequentialAnimation { id: nod; NumberAnimation { target: face; property: "scale"; to: 1.05; duration: 220; easing.type: Easing.OutCubic } NumberAnimation { target: face; property: "scale"; to: 1; duration: 360; easing.type: Easing.OutCubic } }
}
