import QtQuick
import Quickshell

// A global shortcut. It shows up under "Avela" in KDE's settings for shortcuts, where another key can be chosen.
//   Hotkey { name: "clipboard"; text: T.tr("Clipboard"); keys: ["Meta+V"]; onHit: Ui.toggle("clipboard", Windows.screen) }
// owner "plasmashell" answers one of Plasma's own shortcuts while Plasma's shell is not running, with the keys the user has for it there.
Scope {
    id: h
    property string name      // never change it later: the user's key is kept under it
    property string text      // what KDE's settings call it
    property var keys: []     // what it is to begin with
    property string owner: "avela"
    property string from      // the .desktop file (and /action) of a KDE program that has this key by itself: it is borrowed while the shell runs
    signal hit()
    signal letGo()
    Component.onCompleted: Hotkeys.add(h)
    Component.onDestruction: Hotkeys.remove(h)
    Connections { target: Hotkeys; function onKey(owner, name, down) { if (owner === h.owner && name === h.name) { if (down) h.hit(); else h.letGo() } } }
}
