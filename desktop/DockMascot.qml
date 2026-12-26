import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland

// The small avocado that sits on the edge of the dock, if you want it. It never takes a click, and it only moves when something happens.
PanelWindow {
    id: win
    required property var below
    readonly property bool sleeping: Mascot.mood === "asleep"
    readonly property bool wet: Mascot.mood === "rain" || Mascot.mood === "snow"
    screen: below.screen
    WlrLayershell.namespace: "dock"
    WlrLayershell.layer: WlrLayer.Top
    exclusionMode: ExclusionMode.Ignore
    anchors.bottom: true
    margins.bottom: 60
    implicitWidth: 60 * below.count + 20; implicitHeight: 74
    color: "transparent"
    mask: Region {}
    Component.onCompleted: Mascot.eyes++
    Component.onDestruction: Mascot.eyes--
    onSleepingChanged: hop.restart()
    onWetChanged: hop.restart()
    Connections { target: Mascot; function onMusicChanged() { hop.restart() } }

    Item {
        id: seat; x: parent.width - 62; width: 38; height: 38; opacity: win.below.away ? 0 : 1; visible: opacity > 0; y: win.height - 35 + (win.below.away ? 22 : 0)
        Behavior on y { enabled: !Mascot.still; NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: 160 } }
        Image { visible: win.wet; x: -11; y: -23; width: 60; height: 34; source: visible ? Mascot.link("umbrella.svg") : ""; sourceSize: Qt.size(180, 102); mipmap: true }
        Avocado { id: avo; width: 38; ripe: .5; sleeping: win.sleeping || Mascot.mood === "happy"; transformOrigin: Item.Bottom }
        Sign { visible: win.sleeping; x: 27; y: -9; form: "M-24 -26H24L-24 26H24"; size: .17 }
        Sign { visible: win.sleeping; x: 36; y: -20; form: "M-24 -26H24L-24 26H24"; size: .12 }
        Sign { visible: Mascot.mood === "happy"; x: 36; y: -8; form: "M-12 30V-26l40-10v48M-12 31a12 9 0 1 1-.1-1M28 13a12 9 0 1 1-.1-1"; size: .22 }
        Rectangle { visible: Mascot.mood === "low"; x: 26; y: -2; width: 18; height: 18; radius: 9; color: Theme.base; border { width: 1.5; color: Theme.bad } Icon { anchors.centerIn: parent; implicitSize: 10; name: Mascot.battery?.iconName ?? ""; fallback: "battery-low" } }
    }
    component Sign: Shape {
        property string form; property real size
        scale: size; preferredRendererType: Shape.CurveRenderer
        ShapePath { strokeColor: "#3b2f20"; strokeWidth: 27; fillColor: "transparent"; capStyle: ShapePath.RoundCap; joinStyle: ShapePath.RoundJoin; PathSvg { path: form } }
        ShapePath { strokeColor: "#fdf6df"; strokeWidth: 14; fillColor: "transparent"; capStyle: ShapePath.RoundCap; joinStyle: ShapePath.RoundJoin; PathSvg { path: form } }
    }
    SequentialAnimation {
        id: hop; running: false
        onStarted: if (Mascot.still) stop()
        NumberAnimation { target: avo; property: "scale"; to: .92; duration: 140; easing.type: Easing.OutCubic }
        NumberAnimation { target: avo; property: "scale"; to: 1.06; duration: 180; easing.type: Easing.OutCubic }
        NumberAnimation { target: avo; property: "scale"; to: 1; duration: 260; easing.type: Easing.OutCubic }
    }
}
