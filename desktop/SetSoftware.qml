import QtQuick
import QtQuick.Layouts
import Quickshell
import "I18n.js" as T

// The programs on this computer, and the way to remove one. session/software.py knows what goes along and what stays.
SetPage {
    id: pg
    property string want: ""       // a program the launchpad asked for
    property var list: []
    property var rests: []
    property bool looked: false
    property bool packages: true      // Avela can remove what the system installed
    property string raw: ""
    property string error: ""
    property string good: ""
    property string open: ""       // the program whose plan is shown
    property var plan: null
    property string by: "name"
    readonly property var help: SetHelp.software
    readonly property bool busy: help.working
    readonly property var here: T.here()
    function fold(t) { return t.toLowerCase().replace(/\u0307/g, "").replace(/ı/g, "i") }
    function size(b) { return here.formattedDataSize(b, b >= 1024 ** 3 ? 1 : 0, Locale.DataSizeTraditionalFormat) }
    function brief(p) { return p.startsWith(Theme.home + "/") ? "~" + p.slice(Theme.home.length) : p }
    readonly property var shown: {
        const t = fold(q.text.trim()), l = list.filter(p => fold(p.name).includes(t))
        return (by === "size" ? l.sort((a, b) => b.size - a.size) : by === "new" ? l.sort((a, b) => b.at - a.at) : l).map(p => p.id)
    }
    function look(id) { error = ""; good = ""; plan = null; open = id; if (id) help.run(["plan", id]) }
    function act(...args) { error = ""; good = ""; help.run(args) }
    onWantChanged: seek()
    function seek() {
        if (!want || !looked) return
        const id = want.endsWith(".desktop") ? want : want + ".desktop"; want = ""; q.text = ""
        if (list.some(p => p.id === id)) { look(id); found.restart() } else error = "This program is no longer there."
    }
    Timer { id: found; interval: 60; onTriggered: { for (let i = 0; i < rows.count; i++) if (rows.itemAt(i).modelData === pg.open) pg.show(rows.itemAt(i), true) } }
    Component.onCompleted: help.run(["list"])
    Connections { target: DesktopEntries.applications; function onValuesChanged() { pg.help.run(["list"]) } }      // something was installed or removed
    Connections {
        target: pg.help
        function onSaid(args, d) {
            if (args[0] === "plan") { if (args[1] === pg.open) { if (d.error) { pg.error = d.error; pg.open = "" } else pg.plan = d } return }
            if (d.error) { pg.error = d.error; if (args[0] === "remove") pg.look2(args[1]) }
            else if (args[0] === "remove") { pg.good = "The program is removed."; if (pg.open === args[1]) pg.open = ""; Qt.callLater(() => pg.show(went, true)) }
            if (!d.programs) return
            const text = JSON.stringify(d); if (text !== pg.raw) { pg.raw = text; pg.list = d.programs; pg.rests = d.left; pg.packages = d.packages ?? true }
            pg.looked = true; pg.seek()
        }
    }
    function look2(id) { if (open === id) { plan = null; help.run(["plan", id]) } }      // the plan anew, the message stays

    SetNote { text: pg.open ? "" : T.tr(pg.error) }      // with a program open it stands there
    // where new ones come from
    readonly property var store: { DesktopEntries.applications.values; return ["org.kde.discover", "org.manjaro.pamac.manager", "org.gnome.Software", "octopi"].map(i => DesktopEntries.byId(i)).find(a => a) ?? null }
    SetCard { visible: pg.store !== null; SetLine { icon: pg.store?.icon ?? ""; text: T.tr("New programs"); sub: T.tr("They come from the store: no searching the web, no setup files"); SetPill { text: T.tr("Open the store"); on: true; onHit: Start.app(pg.store) } } }
    SetNote { id: went; bad: false; text: T.tr(pg.good) }
    SetCard {
        icon: "folder"; title: T.tr("Left behind"); sub: T.tr("Settings of programs you removed"); visible: pg.rests.length > 0
        Repeater {
            model: ScriptModel { values: pg.rests.map(l => l.path) }
            ColumnLayout {
                id: rest
                required property string modelData
                readonly property var l: pg.rests.find(x => x.path === modelData) ?? { name: "", size: 0, more: false }
                Layout.fillWidth: true; spacing: 8
                SetLine { text: rest.l.name; sub: pg.brief(rest.modelData) + " · " + (rest.l.more ? T.tr("more than") + " " : "") + pg.size(rest.l.size) }
                Flow {
                    Layout.fillWidth: true; spacing: 6
                    SetPill { text: T.tr("Open folder"); Accessible.name: text + ": " + pg.brief(rest.modelData); onHit: Start.go(["xdg-open", rest.modelData.slice(0, rest.modelData.lastIndexOf("/"))]) }
                    SetPill { text: T.tr("Leave it there"); Accessible.name: text + ": " + pg.brief(rest.modelData); usable: !pg.busy; onHit: pg.act("leave", rest.modelData) }
                    SetSure { word: T.tr("Move to trash"); Accessible.name: text + ": " + pg.brief(rest.modelData); usable: !pg.busy; onDone: pg.act("trash", rest.modelData) }
                }
            }
        }
    }
    SetCard {
        icon: "preferences-avela-remove"; title: T.tr("Remove programs"); sub: !pg.looked ? T.tr("Searching") : pg.shown.length + " " + T.tr("programs")
        Flow {
            Layout.fillWidth: true; spacing: 12
            SetField { id: q; width: Math.max(200, Math.min(300, parent.width - order.whole - 12)); height: 32; icon: "search-symbolic"; hint: T.tr("Search programs"); input.Keys.onEscapePressed: text = "" }
            SetChoice { id: order; model: [["name", T.tr("Name")], ["size", T.tr("Size")], ["new", T.tr("Newest first")]]; value: pg.by; onPick: v => pg.by = v }
        }
        SetEmpty { visible: pg.looked && !pg.shown.length; icon: "edit-find"; title: T.tr("No results") }
        Repeater {
            id: rows
            model: ScriptModel { values: pg.shown }
            ColumnLayout {
                id: one
                required property string modelData
                property var p: ({ name: "", icon: "", from: "", size: 0, at: 0, keep: "" })
                readonly property var fresh: pg.list.find(x => x.id === modelData)
                onFreshChanged: if (fresh) p = fresh
                readonly property bool open: pg.open === modelData
                Layout.fillWidth: true; spacing: 10
                RowLayout {
                    spacing: 12
                    SetFace { icon: one.p.icon || "application-x-executable" }
                    SetLine {
                        text: one.p.name
                        sub: [one.p.size ? pg.size(one.p.size) : "", { pacman: T.tr("From the system's packages"), aur: "AUR", flatpak: "Flatpak", appimage: "AppImage", steam: "Steam", entry: T.tr("Only a menu entry"), other: pg.packages ? T.tr("Installed by hand") : T.tr("From the system's packages") }[one.p.from] ?? "", one.p.at ? new Date(one.p.at * 1000).toLocaleDateString(pg.here, Locale.ShortFormat) : "", one.p.keep === "system" ? T.tr("The computer needs it") : ""].filter(x => x).join(" · ")
                        SetPill { visible: one.p.keep === "other" && !pg.packages && pg.store?.id === "org.kde.discover"; text: T.tr("Show in the store"); Accessible.name: text + ": " + one.p.name; onHit: Start.go(["xdg-open", "appstream://" + one.modelData.replace(/\.desktop$/, "")]) }
                        SetPill { id: pill; visible: !one.p.keep || one.open; text: one.open ? T.tr("Close") : T.tr("Remove"); Accessible.name: text + ": " + one.p.name; on: one.open; usable: !pg.busy; onHit: pg.look(one.open ? "" : one.modelData) }
                    }
                }
                Loader { active: one.open; visible: active; Layout.fillWidth: true; Layout.leftMargin: 56; sourceComponent: explain; onLoaded: item.p = Qt.binding(() => one.p) }
            }
        }
    }
    component Say: Text { Layout.fillWidth: true; wrapMode: Text.Wrap; textFormat: Text.PlainText; color: Theme.dim; font.pixelSize: 13; lineHeight: 1.15; visible: text !== ""; Accessible.role: Accessible.StaticText; Accessible.name: text }
    Component { id: explain; ColumnLayout {
        id: ex
        property var p: ({ id: "", name: "", from: "" })
        readonly property var d: pg.plan ?? { names: [], programs: [], files: [], needed: [], left: [], why: "", command: "", about: "", ready: true, root: false }
        readonly property bool may: pg.plan !== null && !d.why
        spacing: 10
        SetNote { text: T.tr(pg.error) }
        Say { visible: !pg.plan; text: T.tr("Looking what goes along") }
        Say { color: Theme.bad; text: ex.d.why ? T.tr(ex.d.why) + (ex.d.needed.length ? " (" + ex.d.needed.join(", ") + ")" : "") : "" }
        Say { color: Theme.ink; text: ex.may && ex.d.programs.length ? T.tr("These programs go too, they belong together:") + " " + ex.d.programs.join(", ") : "" }
        Say { text: ex.may && ex.d.names.length > 1 ? T.tr("These parts go along, nothing else needs them:") + " " + ex.d.names.slice(1).join(", ") : "" }
        Say { text: !ex.may ? "" : ex.p.from === "steam" ? T.tr("Only the entry in the menu goes. Remove the game itself in Steam.") : ex.p.from === "entry" ? T.tr("Only the entry in the menu goes, to the trash. What it starts stays where it is.") : ex.p.from === "appimage" ? T.tr("The program and its entry go to the trash:") + " " + pg.brief(ex.d.files[0] ?? "") : T.tr("Your own files stay.") }
        Say { text: ex.may && ex.d.left.length ? T.tr("Its settings stay too. Afterwards you can move them to the trash:") + "\n" + ex.d.left.map(l => pg.brief(l.path) + " · " + pg.size(l.size)).join("\n") : "" }
        SetWait { visible: pg.busy; step: pg.help.step; word: T.tr("Removing. This can take a moment.") }
        SetWays { visible: ex.may && !pg.busy; can: ex.d.ready; sure: true; root: ex.d.root; word: T.tr("Remove now"); command: ex.d.command; about: T.tr(ex.d.about); onDone: pg.act("remove", ex.p.id, ...ex.d.names) }
    } }
}
