import QtQuick
import Quickshell
import Quickshell.Wayland

// A small sign of Avela on the edge of the dock, if you want it. It never takes a click, and it only moves when something happens.
PanelWindow {
    id: win
    required property var below
    readonly property bool sleeping: Mood.mood === "asleep"
    screen: below.screen
    WlrLayershell.namespace: "dock"
    WlrLayershell.layer: WlrLayer.Top
    exclusionMode: ExclusionMode.Ignore
    anchors.bottom: true
    margins.bottom: 60
    implicitWidth: 60 * below.count + 20; implicitHeight: 74
    color: "transparent"
    mask: Region {}
    Component.onCompleted: Mood.eyes++
    Component.onDestruction: Mood.eyes--
    onSleepingChanged: hop.restart()
    Connections { target: Mood; function onMusicChanged() { hop.restart() } }

    Item {
        id: seat; x: parent.width - 62; width: 38; height: 38; opacity: win.below.away ? 0 : 1; visible: opacity > 0; y: win.height - 35 + (win.below.away ? 22 : 0)
        Behavior on y { enabled: !Mood.still; NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: 160 } }
        Logo { id: sign; x: 6; y: 6; width: 26; tone: Mood.mood === "low" ? Theme.bad : Theme.accent; awake: Mood.mood === "happy" && !Mood.still; pace: 1.8; opacity: win.sleeping ? .5 : 1; transformOrigin: Item.Bottom; Behavior on opacity { NumberAnimation { duration: 700 } } }
        Rectangle { visible: Mood.mood === "low"; x: 26; y: -2; width: 18; height: 18; radius: 9; color: Theme.base; border { width: 1.5; color: Theme.bad } Icon { anchors.centerIn: parent; implicitSize: 10; name: Mood.battery?.iconName ?? ""; fallback: "battery-low" } }
    }
    SequentialAnimation {
        id: hop; running: false
        onStarted: if (Mood.still) stop()
        NumberAnimation { target: sign; property: "scale"; to: .92; duration: 140; easing.type: Easing.OutCubic }
        NumberAnimation { target: sign; property: "scale"; to: 1.06; duration: 180; easing.type: Easing.OutCubic }
        NumberAnimation { target: sign; property: "scale"; to: 1; duration: 260; easing.type: Easing.OutCubic }
    }
}
