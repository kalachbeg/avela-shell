import QtQuick
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: dock
    WlrLayershell.namespace: "avela-dock"
    anchors.bottom: true
    margins.bottom: 8
    implicitHeight: 56; implicitWidth: Math.max(56, row.implicitWidth + 20)
    color: "transparent"
    Rectangle {
        anchors.fill: parent; radius: Theme.radius + 2; color: Theme.surface
        Row {
            id: row; anchors.centerIn: parent; spacing: 4
            DockButton { icon: "view-app-grid-symbolic"; onHit: Ui.toggle("start", dock.screen) }
            // pinned programs that are not running
            Repeater {
                model: Pins.ids
                DockButton {
                    required property string modelData
                    readonly property var entry: DesktopEntries.applications.values.find(a => a.id === modelData) ?? null
                    visible: !!entry && !Windows.list.some(w => w.appId === modelData)
                    icon: entry?.icon ?? ""; onHit: entry.execute()
                }
            }
            Repeater {
                model: ScriptModel { values: Windows.list; objectProp: "window" }
                DockButton {
                    required property var modelData
                    icon: DesktopEntries.heuristicLookup(modelData.appId)?.icon || modelData.appId; open: true; active: modelData.active
                    onHit: Windows.click(modelData); onMiddle: Windows.close(modelData)
                }
            }
        }
    }
}
