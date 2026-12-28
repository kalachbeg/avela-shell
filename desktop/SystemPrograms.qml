import QtQuick
import Quickshell
import "I18n.js" as T

// The programs that ask the most of the computer, with a way to end one.
Column {
    id: root
    property var list: []
    property int count: 5
    signal end(string id)
    property string by: "cpu"
    property string sure: ""      // the program that waits for a second click
    property var told: ({})       // what became of the ones that were asked to end
    property real asked: 0
    property var known: ({})
    property var order: []
    readonly property var here: T.here()
    readonly property real most: Math.max(1, ...order.map(id => known[id]?.[by] ?? 0))
    spacing: 2

    function reset() { sure = ""; told = {}; known = {}; order = []; sort() }
    // while the pointer is on the list nothing changes place, or a click could hit another program
    function sort() {
        const now = {}
        for (const p of list) now[p.id] = p
        const calm = (over.hovered || sure !== "") && order.length > 0
        if (calm) for (const id of order) if (!now[id]) now[id] = known[id]
        known = now
        if (!calm) order = list.slice().sort((a, b) => b[by] - a[by] || b.mem - a.mem).slice(0, count).map(p => p.id)
    }
    function press(id) {
        if (sure !== id) { sure = id; asked = Date.now(); forget.restart() }
        else if (Date.now() - asked > 350) { sure = ""; note(id, "asked"); end(id) }      // a double click does not count as two answers
    }
    function note(id, how) { told = Object.assign({}, told, { [id]: how }); if (how === "asked") late.restart() }
    onListChanged: sort()
    onByChanged: { sure = ""; order = []; sort() }
    Timer { id: forget; interval: 5000; onTriggered: root.sure = "" }
    Timer { id: late; interval: 8000; onTriggered: { const t = {}; for (const id in root.told) t[id] = root.told[id] === "asked" ? (root.list.some(p => p.id === id) ? "late" : "gone") : root.told[id]; root.told = t } }

    Row {
        spacing: 6; bottomPadding: 6
        Chip { text: T.tr("Processor"); on: root.by === "cpu"; onHit: root.by = "cpu"; Accessible.onPressAction: hit() }
        Chip { text: T.tr("Memory"); on: root.by === "mem"; onHit: root.by = "mem"; Accessible.onPressAction: hit() }
    }
    Column {
        width: parent.width
        HoverHandler { id: over }
        move: Transition { Glide { property: "y" } }
        Repeater {
            model: ScriptModel { values: root.order }
            Item {
                id: row
                required property string modelData
                readonly property var me: root.known[modelData] ?? ({ name: "", cpu: 0, mem: 0, can: false })
                readonly property var entry: DesktopEntries.heuristicLookup(me.name)
                readonly property string title: entry?.name || me.name
                readonly property string how: root.told[modelData] ?? ""
                readonly property bool sure: root.sure === modelData
                width: parent?.width ?? 0; height: 40
                opacity: how === "asked" || how === "gone" ? .5 : 1
                Behavior on opacity { Glide { duration: Theme.quick } }
                Accessible.role: Accessible.ListItem; Accessible.name: title + ", " + amount.text
                Rectangle { anchors { fill: parent; leftMargin: -8; rightMargin: -8 } radius: 12; color: Theme.ink; opacity: row.sure ? .1 : on.hovered ? .06 : 0; Behavior on opacity { Glide { duration: Theme.quick } } }
                HoverHandler { id: on }
                Icon { id: pic; anchors.verticalCenter: parent.verticalCenter; implicitSize: 26; name: row.entry?.icon || ({ Avela: "avela-settings", kwin_wayland: "kwin", kwin_x11: "kwin" })[row.me.name] || row.me.name || fallback; fallback: "applications-system" }      // what works in the background has no picture of its own: a wheel says so
                Item {
                    anchors { left: pic.right; leftMargin: 11; right: parent.right; rightMargin: 30; verticalCenter: parent.verticalCenter } height: 26
                    visible: !row.sure
                    Text { anchors { left: parent.left; right: amount.left; rightMargin: 10 } text: row.title; color: Theme.ink; font.pixelSize: 13; elide: Text.ElideRight; textFormat: Text.PlainText }
                    Text {
                        id: amount; anchors.right: parent.right; font.pixelSize: 12; font.features: { "tnum": 1 }
                        color: row.how ? Theme.accent : Theme.dim
                        text: row.how === "asked" ? T.tr("Closing") : row.how === "late" ? T.tr("Still open") : row.how === "gone" ? T.tr("Closed") : row.how ? T.tr("Could not end it")
                            : root.by === "cpu" ? root.here.toString(row.me.cpu, "f", 1) + "%" : root.here.formattedDataSize(row.me.mem, row.me.mem > 1 << 30 ? 1 : 0, Locale.DataSizeTraditionalFormat)
                    }
                    Rectangle {
                        anchors { left: parent.left; right: parent.right; bottom: parent.bottom } height: 4; radius: 2; color: Qt.alpha(Theme.ink, .08)
                        Rectangle { height: 4; radius: 2; color: Theme.fill; width: root.by === "cpu" && row.me.cpu < .05 ? 0 : Math.max(4, parent.width * Math.min(1, row.me[root.by] / (root.by === "cpu" ? Math.max(20, root.most) : root.most))); Behavior on width { Glide { duration: Theme.slow } } }
                    }
                }
                Text { anchors { left: pic.right; leftMargin: 11; right: stop.left; rightMargin: 10; verticalCenter: parent.verticalCenter } visible: row.sure; text: T.tr("End") + " " + row.title + "?"; color: Theme.accent; font.pixelSize: 13; font.weight: Font.DemiBold; elide: Text.ElideRight; textFormat: Text.PlainText }
                MouseArea {
                    id: stop; visible: row.me.can && row.how !== "asked" && row.how !== "gone"
                    anchors { right: parent.right; rightMargin: row.sure ? 0 : -6; verticalCenter: parent.verticalCenter } width: row.sure ? label.implicitWidth + 26 : 26; height: 26; hoverEnabled: true; activeFocusOnTab: true
                    onClicked: root.press(row.modelData); Keys.onReturnPressed: root.press(row.modelData); Keys.onSpacePressed: root.press(row.modelData)
                    Accessible.role: Accessible.Button; Accessible.name: T.tr("End") + " " + row.title + (row.sure ? "?" : ""); Accessible.onPressAction: root.press(row.modelData)
                    Behavior on width { Glide {} }
                    Rectangle { anchors.fill: parent; radius: 13; color: row.sure ? Theme.fill : Qt.alpha(Theme.ink, stop.containsMouse ? .16 : 0); border { width: stop.activeFocus ? 1 : 0; color: Theme.accent } Behavior on color { Tint {} } }
                    Icon { anchors.centerIn: parent; visible: !row.sure; implicitSize: 14; name: "window-close-symbolic"; opacity: stop.containsMouse ? 1 : on.hovered ? .75 : .4 }
                    Text { id: label; anchors.centerIn: parent; visible: row.sure; text: T.tr("End"); color: Theme.dark; font.pixelSize: 11; font.weight: Font.DemiBold }
                }
            }
        }
    }
}
