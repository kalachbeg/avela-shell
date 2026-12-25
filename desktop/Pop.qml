import QtQuick
import Quickshell

// How a panel comes out of the button that opened it, and goes back. The window stays for as long as something can be seen,
// but clicks and keys go to what is below from the moment it closes; opened again halfway it turns around where it is.
//   Pop { id: pop; win: win; name: "control"; onOpened: ... }
//   visible: pop.there; mask: pop.mask; focus while pop.on; on the box: opacity: pop.fade; transform: Scale { xScale: pop.size; ... }
QtObject {
    id: pop
    required property var win
    property string name
    property var place: Ui.screen ?? Quickshell.screens[0]
    readonly property bool wanted: Ui.popup === name
    property bool on: false
    readonly property bool there: on || shown > 0
    signal opened()
    function sync() { if (wanted) { if (win.screen !== place) win.screen = place; on = true; opened() } else on = false }
    onWantedChanged: sync()
    Component.onCompleted: if (wanted) sync()

    // it starts moving when the window is on the screen, so that the beginning is not lost
    readonly property bool up: on && (win.backingWindowVisible || Theme.pace === 0)
    onUpChanged: shown = up ? 1 : 0
    property real shown: 0
    Appear on shown {}
    readonly property real fade: Math.min(1, shown * 1.6)
    readonly property real size: .9 + .1 * shown
    readonly property bool still: shown > .985      // blur behind it only then: it cannot fade
    readonly property Region mask: on ? null : nothing
    readonly property Region nothing: Region {}
}
