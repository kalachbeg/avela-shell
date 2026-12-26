import QtQuick
import Quickshell
import Quickshell.Wayland

// The menu of a right click in the dock, above the icon.
PanelWindow {
    id: win
    Pop { id: pop; win: win; name: "dock"; onOpened: { list.show(Qt.point(Ui.dockX, 0), Ui.dockMenu); keys.forceActiveFocus() } }
    visible: pop.there
    WlrLayershell.namespace: "utility"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: pop.on ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    mask: pop.mask
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.LeftButton | Qt.RightButton; onPressed: Ui.close() }
    Item {
        anchors { fill: parent; bottomMargin: 58 } opacity: pop.fade
        PadMenu { id: list; above: true; onOpenChanged: if (!open) Ui.close() }
    }
    Item { id: keys; focus: true; Keys.onPressed: e => { list.key(e); e.accepted = true } }
}
