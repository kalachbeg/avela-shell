import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Wayland

// The menu of a program in the top bar. Ui.menu() opens it.
PanelWindow {
    id: win
    Pop { id: pop; win: win; name: "tray"; form: box; onOpened: keys.forceActiveFocus() }
    visible: pop.there
    WlrLayershell.namespace: "utility"
    BackgroundEffect.blurRegion: Region { regions: [box.region, ...more.instances] }
    Variants { id: more; model: Theme.sheer ? first.item?.panes ?? [] : []; Region { required property var modelData; item: modelData; radius: Theme.radius } }
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: pop.on ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    mask: pop.mask
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"

    Connections { target: SystemTray.items; function onValuesChanged() { if (pop.on && !SystemTray.items.values.includes(Ui.tray)) Ui.close() } }
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.LeftButton | Qt.RightButton; onClicked: Ui.close() }
    Item {
        id: keys; focus: true
        // the keys go to the menu that was opened last
        Keys.onPressed: e => { let p = first.item; while (p?.sub) p = p.sub; if (e.key === Qt.Key_Escape && !p?.parentPanel) Ui.close(); else p?.key(e); e.accepted = true }
    }
    Joined {
        id: box; color: pop.tone
        x: Math.round(Math.max(8, Math.min(win.width - width - 8, Ui.trayX - width / 2))); y: pop.edge + 12; width: first.item?.width ?? 180; height: first.item?.height ?? 0
        edge: pop.edge; first: pop.first; last: pop.last; from: pop.from[0]; to: pop.from[1]; part: height > 12 ? pop.shown : 0
        Loader {
            id: first; active: pop.there && !!Ui.tray
            sourceComponent: TrayPanel { handle: Ui.tray?.menu ?? null; name: Ui.tray?.title || Ui.tray?.id || "" }
        }
    }
}
