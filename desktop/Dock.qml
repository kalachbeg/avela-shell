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
                    visible: !!entry && !running.ids.includes(modelData)
                    icon: entry?.icon ?? ""; onHit: entry.execute()
                }
            }
            Repeater {
                id: running
                property var ids: []
                function read() { const r = []; for (let i = 0; i < count; i++) { const o = itemAt(i); if (o) r.push(o.appId) } ids = r }
                model: Windows.model
                onItemAdded: Qt.callLater(read); onItemRemoved: Qt.callLater(read)
                DockButton {
                    required property int index
                    required property var model
                    readonly property string appId: String(model.AppId ?? "").replace(/\.desktop$/, "")
                    readonly property var entry: DesktopEntries.heuristicLookup(appId)
                    onAppIdChanged: Qt.callLater(running.read)
                    icon: entry?.icon || appId; open: true; active: model.IsActive === true
                    onHit: Windows.click(index, active); onMiddle: Windows.close(index)
                }
            }
        }
    }
}
