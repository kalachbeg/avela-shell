import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Wayland

// The menu of a program in the top bar. Ui.menu() opens it.
PanelWindow {
    id: win
    visible: Ui.popup === "tray"
    screen: Ui.screen ?? Quickshell.screens[0]
    WlrLayershell.namespace: "on-screen-display"
    BackgroundEffect.blurRegion: Region { item: Theme.sheer ? first.item : null; radius: Theme.radius }
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    onVisibleChanged: if (visible) keys.forceActiveFocus()

    Connections { target: SystemTray.items; function onValuesChanged() { if (win.visible && !SystemTray.items.values.includes(Ui.tray)) Ui.close() } }
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.LeftButton | Qt.RightButton; onClicked: Ui.close() }
    Item {
        id: keys; focus: true
        // the keys go to the menu that was opened last
        Keys.onPressed: e => { let p = first.item; while (p?.sub) p = p.sub; if (e.key === Qt.Key_Escape && !p?.parentPanel) Ui.close(); else p?.key(e); e.accepted = true }
    }
    Loader {
        id: first; active: win.visible && !!Ui.tray
        sourceComponent: TrayPanel {
            handle: Ui.tray?.menu ?? null; name: Ui.tray?.title || Ui.tray?.id || ""
            x: Math.max(8, Math.min(win.width - width - 8, Ui.trayX - width / 2)); y: 52
        }
    }
}
