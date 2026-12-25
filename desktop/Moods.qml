import QtQuick
import Quickshell
// Focus and game mode run in the shell, once for all screens.
Scope {
    Component.onCompleted: { Focus.keeper = true; Focus.look() }
    GameWatch {}
}
