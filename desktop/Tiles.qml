import QtQuick
import Quickshell
import Quickshell.Io

// Windows that arrange themselves: KWin does it, see session/tiles.js. Here it only hears what was chosen. When the shell ends session/shell.sh takes it away again.
Scope {
    id: root
    readonly property string wish: !Prefs.ready || Prefs.inWindow ? "" : Prefs.tiles === "off" ? "off" : Prefs.tiles + " " + Prefs.gap
    property string did: "off"
    onWishChanged: calm.restart()
    Timer { id: calm; interval: 300; onTriggered: if (root.wish && root.wish !== root.did && !work.running) work.exec([Prefs.folder + "/session/tiles.sh", ...(root.did = root.wish).split(" ")]) }
    Process { id: work; onExited: if (root.did !== root.wish) calm.restart() }
    // a KWin that was started anew knows nothing of it; the shell lives on and sees that its screens came back
    Connections { target: Quickshell; function onScreensChanged() { if (root.did !== "off") anew.restart() } }
    Timer { id: anew; interval: 2500; onTriggered: if (work.running) restart(); else if (root.did !== "off" && root.did === root.wish) work.exec([Prefs.folder + "/session/tiles.sh", "still", ...root.did.split(" ")]) }
}
