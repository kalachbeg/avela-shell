//@ pragma UseQApplication
//@ pragma IconTheme Avela
import QtQuick
import Quickshell

// Avela as a shell of its own: everything on the screen except the windows. KWin manages those.
ShellRoot {
    settings.watchFiles: Quickshell.env("AVELA_LIVE") === "1"      // an update must not reload the running shell, least of all while locked
    Variants {
        model: Quickshell.screens
        Scope {
            id: screen
            required property var modelData
            Wallpaper { screen: screen.modelData; ledge: dock.ledge }
            TopBar { screen: screen.modelData }
            Dock { id: dock; screen: screen.modelData }
        }
    }
    SystemPanel {}
    Launchpad {}
    Welcome {}
    ControlPanel {}
    PhonePanel {}
    VolumeHint {}
    Hint {}
    PlasmaKeys {}
    Binding { target: Hotkeys; property: "on"; value: true }
    Lock {}
    Notifications {}
    History {}
    Clipboard {}
    TrayMenu {}
    DockMenu {}
    DeskPopup {}
    WidgetGallery {}
    BackupWatch {}
    SystemGlass {}
    Moods {}
    Binding { target: Colours; property: "keeper"; value: true }
}
