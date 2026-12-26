import QtQuick
import "I18n.js" as T

// Folders one works in: the branch, how many files are changed, and what was not sent or fetched yet. Git is only read; a click opens the folder.
Widget {
    id: me
    readonly property var folders: it.folders ?? []
    readonly property int most: look === "open" ? 1 : ({ s: 2, m: 3, l: 5 })[size]
    readonly property var list: sample ? [{ name: "avela", branch: "main", changed: 0, ahead: 2, behind: 0, last: 1 }, { name: "guitar-tuner", branch: "new-strings", changed: 4, ahead: 0, behind: 0, last: 1 }, { name: "recipes", branch: "main", changed: 0, ahead: 0, behind: 3, last: 1 }, { name: "website", branch: "summer", changed: 11, ahead: 1, behind: 0, last: 1 }, { name: "dotfiles", branch: "main", changed: 0, ahead: 0, behind: 0, last: 1 }].slice(0, most) : (read.got ?? folders.map(p => ({ path: p, name: p.split("/").pop(), wait: true }))).slice(0, most)
    function status(p) { return p.wait ? "…" : p.error === "gone" ? T.tr("The folder is gone") : p.error ? T.tr("Cannot be read") : p.changed ? T.tr(p.changed === 1 ? "%1 file changed" : "%1 files changed").replace("%1", p.changed) : T.tr("Nothing changed") }
    words: list.length ? list.map(p => p.name + (p.branch ? ", " + p.branch : "") + ", " + status(p)).join(". ") : T.tr("Choose folders")
    uses: true
    more: [{ text: T.tr("Choose folders") + " …", icon: "folder-symbolic", run: () => choose() }, ...parts.entries]
    WidgetParts { id: parts; of: me; all: [["branch", T.tr("Branch")], ["way", T.tr("Not sent or fetched")]] }
    Reads { id: read; seen: me.seen && !me.sample; every: 60; watch: me.folders.slice(0, me.most).reduce((a, p) => [...a, p + "/.git/index", p + "/.git/logs/HEAD"], []); command: me.folders.length ? ["projects.py", "state", ...me.folders.slice(0, me.most)] : [] }
    function choose() { if (!sample) Projects.pick(me, 5, l => change({ folders: l })) }
    function show(p) { if (!sample && p?.path) Start.go(["xdg-open", p.path]) }
    function hit() { if (!list.length) choose(); else show(under ?? list[0]) }
    property var under: null      // the folder the pointer is on
    WidgetAsk { visible: !me.list.length; of: me; icon: "folder"; text: T.tr("Choose folders") }

    // arrows with how many
    component Way: Row { property int up; property int down; property real px: 13; spacing: 6; visible: parts.has("way") && (up > 0 || down > 0)
        Text { visible: parent.up > 0; text: "↑" + parent.up; color: me.tint; font.pixelSize: parent.px; font.weight: Font.Bold }
        Text { visible: parent.down > 0; text: "↓" + parent.down; color: me.ink; font.pixelSize: parent.px; font.weight: Font.Bold } }
    Column {
        visible: me.look !== "open"; anchors { fill: parent; leftMargin: 8; rightMargin: 8; topMargin: 8; bottomMargin: 8 }
        Repeater {
            model: me.look === "open" ? [] : me.list
            Item {
                id: one
                required property var modelData
                required property int index
                width: parent.width; height: parent.height / Math.max(me.size === "l" ? 4 : 2, me.list.length)
                Accessible.role: Accessible.Button; Accessible.name: modelData.name + ", " + me.status(modelData); Accessible.onPressAction: me.show(modelData)
                Rectangle { anchors { fill: parent; margins: 2 } radius: Theme.radius; color: Qt.alpha(me.ink, over.hovered ? .1 : 0) }
                Rectangle { id: dot; x: 12; anchors.verticalCenter: name.verticalCenter; width: 9; height: 9; radius: 5; color: one.modelData.changed ? me.tint : "transparent"; border { width: one.modelData.changed ? 0 : 1.5; color: Qt.alpha(me.ink, .4) } }
                Text { id: name; x: 30; y: parent.height / 2 - height + 1; width: Math.min(implicitWidth, parent.width - x - (branch.visible ? branch.width + 22 : 12)); text: one.modelData.name; color: me.ink; font.family: me.face("grotesk"); font.variableAxes: me.axes("grotesk", Font.Bold); font.pixelSize: 17; font.weight: Font.Bold; elide: Text.ElideRight; textFormat: Text.PlainText }
                Text { id: branch; visible: me.size !== "s" && text !== "" && parts.has("branch"); anchors { right: parent.right; rightMargin: 12; baseline: name.baseline } width: Math.min(implicitWidth, 120); text: one.modelData.branch ?? ""; color: me.dim; font.family: me.face("mono"); font.variableAxes: me.axes("mono", Font.Normal); font.pixelSize: 12; elide: Text.ElideRight; textFormat: Text.PlainText }
                Text { x: 30; y: name.y + name.height; width: parent.width - x - 14 - (way.visible ? way.width + 6 : 0); text: me.status(one.modelData); color: me.dim; font.pixelSize: 13; elide: Text.ElideRight }
                Way { id: way; anchors { right: parent.right; rightMargin: 12 } y: name.y + name.height; up: one.modelData.ahead ?? 0; down: one.modelData.behind ?? 0 }
                HoverHandler { id: over; enabled: !me.sample; cursorShape: Qt.PointingHandCursor; onHoveredChanged: if (hovered) me.under = one.modelData; else if (me.under === one.modelData) me.under = null }
            }
        }
    }
    // one project as a line in a terminal
    Loader { active: me.look === "open" && me.list.length > 0; anchors.fill: parent; sourceComponent: Item {
        id: big
        readonly property var p: me.list[0]
        WidgetWord { id: a; x: 6; y: (parent.height - base - under.height - 14) / 2; text: big.p.name; like: "H"; tall: me.size === "s" ? 24 : 42; most: parent.width - 12; family: me.face("mono"); weight: 700; color: me.ink; tight: -.05 }
        Row { id: under; x: 6; y: a.y + a.base + 16; spacing: 10
            Text { width: Math.min(implicitWidth, big.width * .45); text: big.p.branch ?? ""; visible: text !== "" && parts.has("branch"); color: me.tint; font.family: me.face("mono"); font.variableAxes: me.axes("mono", Font.Bold); font.pixelSize: 16; font.weight: Font.Bold; elide: Text.ElideRight; textFormat: Text.PlainText }
            Text { text: me.status(big.p); color: me.dim; font.family: me.face("mono"); font.variableAxes: me.axes("mono", Font.Normal); font.pixelSize: 16 }
            Way { px: 16; up: big.p.ahead ?? 0; down: big.p.behind ?? 0 } }
    } }
}
