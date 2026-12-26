import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

PanelWindow {
    id: dock
    WlrLayershell.namespace: "dock"
    BackgroundEffect.blurRegion: Region { item: Theme.sheer ? face : null; radius: Theme.radius }
    anchors.bottom: true
    // away: it slides below the edge and leaves two pixels there; the pointer on them brings it back
    readonly property bool full: Windows.filled(screen)
    readonly property bool free: Prefs.dock === "hidden" || (Prefs.dock === "away" && full)
    readonly property bool away: free && !held && !peek.visible
    property bool held: false
    HoverHandler { id: over; onHoveredChanged: if (hovered) { late.stop(); dock.held = true } else late.restart() }
    Timer { id: late; interval: 350; onTriggered: dock.held = false }
    exclusiveZone: free ? 0 : 60
    mask: Region { x: 0; width: dock.width; y: dock.away ? 58 : 0; height: dock.away ? 2 : 60 }
    implicitHeight: 60; implicitWidth: row.implicitWidth + 20
    color: "transparent"

    LazyLoader { active: Mascot.dock && !Game.on; DockMascot { below: dock } }
    Binding { target: Ui; property: "padX"; value: (dock.screen.width - dock.width) / 2 + 40 }

    DockPreview { id: peek; screen: dock.screen; apps: dock.apps; left: (dock.screen.width - dock.width) / 2 }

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

    // Meta+1 to Meta+9, as in Plasma: the programs from the left
    Variants { model: dock.screen === Quickshell.screens[0] ? [1, 2, 3, 4, 5, 6, 7, 8, 9] : []
        Hotkey { required property int modelData; owner: "plasmashell"; name: "activate task manager entry " + modelData; text: name; keys: ["Meta+" + modelData]; onHit: if (dock.apps[modelData - 1]) dock.hit(dock.apps[modelData - 1]) } }

    Surface {
        id: face; width: parent.width; height: 52
        y: dock.away ? 62 : 0
        visible: y < 61
        Behavior on y { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
        Row {
            id: row; anchors.centerIn: parent; spacing: 0
            DockButton { icon: "avela-start"; onHit: Ui.toggle("launchpad", dock.screen) }
            Repeater {
                model: ScriptModel { values: dock.apps; objectProp: "id" }
                DockButton {
                    required property var modelData
                    readonly property var entry: DesktopEntries.applications.values.find(a => a.id === modelData.id) ?? null
                    icon: entry?.icon || modelData.id; open: modelData.windows.length > 0; count: modelData.windows.length; active: modelData.windows.some(w => w.active)
                    // every window shrinks to its icon
                    readonly property string where: x + " " + dock.width + modelData.windows.map(w => w.id)
                    onWhereChanged: Qt.callLater(() => { for (const w of modelData.windows) Windows.home(w, this) })
                    onContainsMouseChanged: peek.over(this, modelData.id, containsMouse)
                    onPressed: peek.hush(this)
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
