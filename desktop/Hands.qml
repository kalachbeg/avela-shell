import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Mpris

// The keys for music and brightness. The window manager passes them on, see session/hyprland.lua.
Scope {
    readonly property var player: Mpris.players.values.find(p => p.isPlaying) ?? Mpris.players.values[0] ?? null
    GlobalShortcut { appid: "avela"; name: "media-play"; description: "Play or pause"; onPressed: if (player?.canTogglePlaying) player.togglePlaying() }
    GlobalShortcut { appid: "avela"; name: "media-next"; description: "Next track"; onPressed: if (player?.canGoNext) player.next() }
    GlobalShortcut { appid: "avela"; name: "media-previous"; description: "Previous track"; onPressed: if (player?.canGoPrevious) player.previous() }
    GlobalShortcut { appid: "avela"; name: "media-stop"; description: "Stop the music"; onPressed: if (player?.canControl) player.stop() }
    GlobalShortcut { appid: "avela"; name: "brighter"; description: "Brighter screen"; onPressed: Screens.step(.05) }
    GlobalShortcut { appid: "avela"; name: "darker"; description: "Darker screen"; onPressed: Screens.step(-.05) }
}
