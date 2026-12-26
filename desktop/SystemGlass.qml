import QtQuick
import Quickshell
import Quickshell.Io

// The windows and menus of KDE follow the glass of the panels, see session/glass.sh. When the shell ends session/shell.sh gives everything back.
Scope {
    id: root
    readonly property string wish: Prefs.ready ? Theme.material.plain ? "plain 0" : Theme.material.kind + " " + Theme.material.windows(Behind.hardest) : ""
    onWishChanged: calm.restart()
    Timer { id: calm; interval: Behind.known || Theme.material.plain ? 900 : 4000; onTriggered: if (root.wish && !work.running) work.exec([Prefs.folder + "/session/glass.sh", "on", ...(work.did = root.wish).split(" ")]) }
    Process { id: work; property string did; onExited: if (did !== root.wish) calm.restart() }
}
