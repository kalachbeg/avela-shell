//@ pragma UseQApplication
//@ pragma IconTheme Avela
import QtQuick
import Quickshell
import "I18n.js" as T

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
    // what these panels do while they are closed: the first start, the reminders of the calendar, the history of the clipboard and its key
    readonly property bool first: Prefs.ready && !Prefs.welcomed
    onFirstChanged: if (first) Ui.need("welcome")
    readonly property bool reminds: Cal.back
    readonly property bool copies: Clip.known
    Hotkey { owner: "plasmashell"; name: "show-on-mouse-pos"; text: T.tr("Clipboard"); keys: ["Meta+V"]; onHit: Ui.toggle("clipboard", Windows.screen) }
    LazyLoader { active: Ui.used.includes("system"); SystemPanel {} }
    LazyLoader { active: Ui.used.includes("launchpad"); Launchpad {} }
    LazyLoader { active: Ui.used.includes("welcome"); Welcome {} }
    LazyLoader { active: Ui.used.includes("control"); ControlPanel {} }
    VolumeHint {}
    Hint {}
    PlasmaKeys {}
    Binding { target: Hotkeys; property: "on"; value: true }
    Lock {}
    Notifications {}
    LazyLoader { active: Ui.used.includes("history"); History {} }
    LazyLoader { active: Ui.used.includes("clipboard"); Clipboard {} }
    TrayMenu {}
    DockMenu {}
    DeskPopup {}
    LazyLoader { active: Ui.used.includes("widgets"); WidgetGallery {} }
    BackupWatch {}
    SystemGlass {}
    Tiles {}
    Moods {}
    Binding { target: Colours; property: "keeper"; value: true }
}
