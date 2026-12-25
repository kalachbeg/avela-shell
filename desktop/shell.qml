//@ pragma UseQApplication
//@ pragma IconTheme Avela
import QtQuick
import Quickshell

// Avela as a shell of its own: everything on the screen except the windows. Hyprland manages those, with the rules in session/hyprland.lua.
ShellRoot {
    settings.watchFiles: Quickshell.env("AVELA_LIVE") === "1"      // an update must not reload the running shell, least of all while locked
    Variants {
        model: Quickshell.screens
        Scope {
            id: screen
            required property var modelData
            Wallpaper { screen: screen.modelData }
            Weather { screen: screen.modelData }
            TopBar { screen: screen.modelData }
            Dock { screen: screen.modelData }
        }
    }
    SystemPanel {}
    Launchpad {}
    Welcome {}
    ControlPanel {}
    VolumeHint {}
    Lock {}
    Notifications {}
    History {}
    Switcher {}
    Clipboard {}
    Shot {}
    Hands {}
    TrayMenu {}
}
