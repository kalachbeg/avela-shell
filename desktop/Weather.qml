import QtQuick
import Quickshell
import Quickshell.Services.UPower
import Quickshell.Wayland
import "fall"

// Quiet snow or rain between the wallpaper and the windows, drawn together with the wallpaper. Never takes input.
// Behind windows that hide the wallpaper and on a locked one it stands still; game mode, the power saver and nobody being there end it until later.
Item {
    id: sky
    required property var screen
    property url picture
    property rect ledge
    readonly property bool wanted: Prefs.weather !== "off" && !Game.on && PowerProfiles.profile !== PowerProfile.PowerSaver && !away.isIdle
    readonly property bool going: !Ui.locked && !Windows.hidden(screen)
    readonly property real amount: ({ light: .3, heavy: 1 })[Prefs.fall] ?? .55
    IdleMonitor { id: away; enabled: Prefs.weather !== "off"; timeout: Number(Quickshell.env("AVELA_AWAY")) || 300 }
    property bool up: false      // the last ones may melt away first, if somebody sees it
    function look() { if (wanted) up = true; else if (!going) up = false }
    onWantedChanged: look()
    onGoingChanged: look()
    Component.onCompleted: look()
    Loader {
        anchors.fill: parent; active: sky.up
        sourceComponent: Fall { id: fall
            onGoneChanged: if (gone && !sky.wanted) sky.up = false
            rain: Prefs.weather === "off" ? wet : Prefs.weather === "rain"; amount: sky.wanted ? sky.amount : 0; picture: sky.picture; ledge: sky.ledge
            Connections { target: Beat; enabled: sky.going; function onBeat(s) { fall.step(s) } }
            readonly property bool moves: sky.going
            onMovesChanged: Beat.ears += moves ? 1 : -1
            Component.onCompleted: if (moves) Beat.ears++
            Component.onDestruction: if (moves) Beat.ears--
        }
    }
}
