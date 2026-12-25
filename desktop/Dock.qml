import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

PanelWindow {
    id: dock
    WlrLayershell.namespace: "avela-dock"
    anchors.bottom: true
    margins.bottom: 8
    implicitHeight: 52; implicitWidth: row.implicitWidth + 20
    color: "transparent"

    Binding { target: Ui; property: "padX"; value: (dock.screen.width - dock.width) / 2 + 40 }

    // pinned programs in their own order, then the others that are open
    readonly property var apps: {
        const open = {}, name = w => DesktopEntries.heuristicLookup(w.appId)?.id ?? w.appId
        for (const w of Windows.list) { const n = name(w); if (!open[n]) open[n] = []; open[n].push(w) }
        return [...Pins.ids.filter(id => open[id] || DesktopEntries.applications.values.some(a => a.id === id)), ...Object.keys(open).filter(id => !Pins.ids.includes(id))]
            .map(id => ({ id: id, windows: open[id] ?? [] }))
    }
    // one window: show or put away; more: the next one
    function hit(app) {
        const w = app.windows
        if (!w.length) DesktopEntries.applications.values.find(a => a.id === app.id)?.execute()
        else { const i = w.findIndex(x => x.active); Windows.click(i < 0 ? w[0] : w[(i + 1) % w.length]) }
    }

    Surface {
        anchors.fill: parent
        Row {
            id: row; anchors.centerIn: parent; spacing: 0
            DockButton { icon: "avela-start"; onHit: Ui.toggle("launchpad", dock.screen) }
            Repeater {
                model: ScriptModel { values: dock.apps; objectProp: "id" }
                DockButton {
                    required property var modelData
                    readonly property var entry: DesktopEntries.applications.values.find(a => a.id === modelData.id) ?? null
                    icon: entry?.icon || modelData.id; open: modelData.windows.length > 0; active: modelData.windows.some(w => w.active)
                    onHit: dock.hit(modelData)
                    onMiddle: { const w = modelData.windows.find(x => x.active) ?? modelData.windows[0]; if (w) Windows.close(w) }
                }
            }
            DockButton {
                icon: trash.full ? "avela-trash-full" : "avela-trash"; onHit: Quickshell.execDetached(["dolphin", "--new-window", "trash:/"])
                Process { id: trash; property bool full: false; command: ["sh", "-c", "ls -A \"${XDG_DATA_HOME:-$HOME/.local/share}/Trash/files\" 2>/dev/null | head -1"]; stdout: StdioCollector { onStreamFinished: trash.full = text.trim() !== "" } }
                Timer { interval: 3000; running: true; repeat: true; triggeredOnStart: true; onTriggered: trash.running = true }
            }
        }
    }
}
