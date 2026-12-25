//@ pragma UseQApplication
//@ pragma IconTheme Avela
import QtQuick
import Quickshell

// Avela as a shell of its own: everything on the screen except the windows. KWin manages those.
ShellRoot {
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
    StartMenu {}
    Launchpad {}
    ControlPanel {}
    VolumeHint {}
    Lock {}
    Notifications {}
}
