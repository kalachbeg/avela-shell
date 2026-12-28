import QtQuick
import Quickshell
import Quickshell.Io
// Focus and game mode run in the shell, once for all screens.
Scope {
    Component.onCompleted: { Focus.keeper = true; Focus.look() }
    GameWatch {}
    MiddleWatch {}
    // after the very first login: the icon packs and pointers nobody has seen yet, drawn while the desktop can be used already
    Timer { interval: 3000; running: Ui.drawn; onTriggered: rest.running = true }
    Process { id: rest; command: ["sh", "-c", '[ ! -e "$HOME/.local/state/avela/rest" ] || { nice -n 15 "$0" rest; echo done; }', Prefs.folder + "/session/prepare"]; stdout: StdioCollector { onStreamFinished: if (text) Colours.refresh() } }
}
