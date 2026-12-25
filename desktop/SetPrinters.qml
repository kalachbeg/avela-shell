import QtQuick
import QtQuick.Layouts
import Quickshell
import "I18n.js" as T

// The printers of CUPS and what waits for them.
SetPage {
    id: pg
    property var d: ({ service: "", arch: false, printers: [], jobs: [] })
    property string raw: ""
    property string error: ""
    property string good: ""
    property string open: ""       // the printer whose choices are shown
    property bool adding: false
    property bool looked: false    // the search has answered
    property var found: []
    readonly property var help: SetHelp.printers
    readonly property string todo: !d.arch ? "" : d.service === "missing" ? "sudo pacman -S cups && sudo systemctl enable --now cups.service" : d.service === "off" ? "sudo systemctl enable --now cups.service" : ""
    function look() { if (!help.now) help.run(["list"]) }
    function act(...args) { error = ""; good = ""; help.run(args) }
    function search() { found = []; looked = false; SetHelp.search.run(["found"]) }
    Component.onCompleted: look()
    onGoodChanged: if (good) gone.restart()
    Timer { id: gone; interval: 8000; onTriggered: pg.good = "" }
    Timer { interval: 4000; running: true; repeat: true; onTriggered: pg.look() }
    Connections {
        target: pg.help
        function onSaid(args, d) {
            if (d.error) pg.error = d.error; else if (args[0] === "test") pg.good = "The test page is on its way."; else if (args[0] === "add") { pg.adding = false; pg.good = "The printer is ready." }
            if (!d.service) return
            const text = JSON.stringify([d.service, d.printers, d.jobs]); if (text !== pg.raw) { pg.raw = text; pg.d = d }      // what has not changed stays as it is, the keyboard too
        }
    }
    Connections { target: SetHelp.search; function onSaid(args, d) { pg.looked = true; pg.found = d.found ?? []; if (d.error) pg.error = d.error } }

    SetCard {
        visible: pg.d.service === "missing" || pg.d.service === "off"
        SetEmpty {
            icon: "printer"; title: pg.d.service === "off" ? T.tr("The print service is not running") : T.tr("Printing is not set up on this computer")
            text: pg.d.service === "off" ? T.tr("CUPS is installed but turned off. Once it is started, your printers appear here by themselves.") : T.tr("The print service CUPS is missing. Install the package cups and start its service, then your printers appear here by themselves.")
        }
        Text { visible: pg.todo !== ""; Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.Wrap; text: T.tr("Type this in a terminal, it asks for your password:"); color: Theme.dim; font.pixelSize: 12 }
        Rectangle {
            visible: pg.todo !== ""; Layout.fillWidth: true; implicitHeight: Math.max(48, line.implicitHeight + 24); radius: 14; color: Qt.alpha(Theme.ink, .06)
            TextEdit { id: line; anchors { left: parent.left; leftMargin: 16; right: copy.left; rightMargin: 12; verticalCenter: parent.verticalCenter } readOnly: true; selectByMouse: true; wrapMode: TextEdit.Wrap; textFormat: TextEdit.PlainText; text: pg.todo; color: Theme.ink; selectionColor: Theme.fill; font { family: "monospace"; pixelSize: 13 } Accessible.name: text }
            SetPill { id: copy; property bool did: false; anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter } text: did ? T.tr("Copied") : T.tr("Copy"); on: did; onHit: { Quickshell.clipboardText = pg.todo; did = true; back.restart() }
                Timer { id: back; interval: 1800; onTriggered: copy.did = false } }
        }
    }
    SetNote { text: T.tr(pg.error) }
    SetNote { bad: false; text: T.tr(pg.good) }
    SetCard {
        icon: "printer"; title: T.tr("Printers"); visible: pg.d.service === "on"
        corner: SetPill { text: pg.adding ? T.tr("Close") : T.tr("Add printer"); on: pg.adding; onHit: { pg.adding = !pg.adding; if (pg.adding) pg.search() } }
        SetEmpty { visible: pg.d.printers.length === 0 && !pg.adding; icon: "printer"; title: T.tr("No printers yet"); text: T.tr("Turn the printer on, connect it by cable or network, and choose Add printer.") }
        Repeater {
            model: ScriptModel { values: pg.d.printers.map(p => p.id) }
            ColumnLayout {
                id: one
                required property string modelData
                property var p: ({ name: modelData, place: "", state: "idle", default: false })
                readonly property var fresh: pg.d.printers.find(p => p.id === modelData)
                onFreshChanged: if (fresh) p = fresh
                readonly property int waiting: pg.d.jobs.filter(j => j.printer === modelData).length
                readonly property bool open: pg.open === modelData
                Layout.fillWidth: true; spacing: 10
                RowLayout {
                    spacing: 12
                    SetFace { icon: "printer"; lively: one.p.state === "printing" }
                    SetLine {
                        text: one.p.name
                        sub: [{ idle: T.tr("Ready"), printing: T.tr("Printing"), paused: T.tr("Paused"), trouble: T.tr("Needs your attention") }[one.p.state], one.p.default ? T.tr("Default printer") : "", one.waiting ? T.tr("Waiting") + ": " + one.waiting : "", one.p.place].filter(x => x).join(" · ")
                        SetPill { text: T.tr("Options"); Accessible.name: T.tr("Options") + ": " + one.p.name; on: one.open; onHit: pg.open = one.open ? "" : one.modelData }
                    }
                }
                Flow {
                    visible: one.open; Layout.fillWidth: true; Layout.leftMargin: 56; spacing: 6
                    SetPill { visible: !one.p.default; usable: !pg.help.working; text: T.tr("Use as default"); onHit: pg.act("default", one.modelData) }
                    SetPill { usable: !pg.help.working; text: one.p.state === "paused" ? T.tr("Resume") : T.tr("Pause"); onHit: pg.act(one.p.state === "paused" ? "resume" : "pause", one.modelData) }
                    SetPill { usable: !pg.help.working && one.p.state !== "paused"; text: T.tr("Print a test page"); onHit: pg.act("test", one.modelData) }
                    SetSure { usable: !pg.help.working; onDone: pg.act("remove", one.modelData) }
                }
            }
        }
    }
    SetCard {
        icon: "edit-find"; title: T.tr("Found nearby"); sub: T.tr("Turn the printer on and connect it by cable or network."); visible: pg.adding && pg.d.service === "on"
        corner: SetPill { visible: pg.looked; text: T.tr("Search again"); onHit: { pg.error = ""; pg.search() } }
        SetLine { visible: !pg.looked; text: T.tr("Searching"); sub: T.tr("This takes a few seconds") }
        SetLine { visible: pg.looked && !pg.found.length; text: T.tr("No printer found") }
        Repeater {
            model: pg.found
            RowLayout {
                id: near; required property var modelData
                Layout.fillWidth: true; spacing: 12
                SetFace { icon: near.modelData.usb ? "printer" : "printer-network" }
                SetLine { text: near.modelData.name; sub: near.modelData.usb ? "USB" : T.tr("Network"); SetPill { text: T.tr("Add"); Accessible.name: T.tr("Add") + ": " + near.modelData.name; usable: !pg.help.working; onHit: pg.act("add", near.modelData.uri, near.modelData.name, near.modelData.model) } }
            }
        }
    }
    SetCard {
        icon: "document-print"; title: T.tr("Waiting to be printed"); visible: pg.d.jobs.length > 0
        Repeater {
            model: ScriptModel { values: pg.d.jobs.map(j => j.id) }
            SetLine {
                id: job; required property string modelData
                property var j: ({ name: "", printer: "", size: 0 })
                readonly property var fresh: pg.d.jobs.find(j => j.id === modelData)
                onFreshChanged: if (fresh) j = fresh
                text: j.name || T.tr("Untitled"); sub: (pg.d.printers.find(p => p.id === j.printer)?.name ?? j.printer) + " · " + Qt.locale().formattedDataSize(j.size, 0, Locale.DataSizeTraditionalFormat)
                SetPill { text: T.tr("Cancel printing"); Accessible.name: T.tr("Cancel printing") + ": " + job.text; usable: !pg.help.working; onHit: pg.act("cancel", job.modelData) }
            }
        }
    }
}
