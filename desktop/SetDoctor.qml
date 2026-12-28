import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "I18n.js" as T

// Something does not work: a look at it with fixed rules, in plain words, with one next step. See session/doctor.py.
SetPage {
    id: pg
    // [what session/doctor.py calls it, what a person would say, what is looked at, icon]
    readonly property var topics: [["sound", "No sound", "Sound", "audio-card"], ["internet", "No internet", "Internet", "network-wireless"], ["bluetooth", "Bluetooth does not work", "Bluetooth", "preferences-system-bluetooth"], ["screen", "The picture is wrong", "Picture and graphics", "video-display"],
        ["printing", "The printer does not print", "Printers", "printer"], ["disk", "The disk is full", "Disk", "drive-harddisk"], ["slow", "The computer is slow", "Speed", "preferences-system-performance"], ["programs", "A program closes by itself", "Programs", "applications-other"]]
    property var asked: []         // the ones that are looked at or were
    property var got: ({})         // topic: its results
    readonly property var open: asked.filter(t => !got[t])
    readonly property var all: [].concat(...asked.map(t => got[t] ?? []))
    readonly property int wrong: all.filter(r => r.state === "bad" || r.state === "warn").length
    readonly property int unsure: all.filter(r => r.state === "unknown").length
    property string error: ""
    function well(t) { return asked.length > 1 && !!got[t] && !got[t].some(r => ["bad", "warn", "unknown"].includes(r.state)) }
    function words(t, args) { return T.tr(t).replace(/%(\d)/g, (all, n) => args[n - 1] ?? all) }
    function look(list) { error = ""; asked = list; got = ({}); room = null; crashes = null; report = false; ask.exec(cmd("check", ...list)) }
    function put(list, r) { const g = Object.assign({}, got); for (const t of list) g[t] = r; got = g }
    function cmd(...a) { return ["python3", "-I", Prefs.folder + "/session/doctor.py", ...a] }
    Process {
        id: ask
        stdout: SplitParser { onRead: line => { let d; try { d = JSON.parse(line) } catch (e) { return } if (!pg.asked.includes(d.topic)) return; pg.put([d.topic], d.results); if (d.topic === "programs") closed.running = true } }
        onExited: { if (pg.open.length) pg.put(pg.open, [{ state: "unknown", text: "This could not be checked", hint: "", args: [] }]); pg.again() }
    }
    // after a change only its own topic is looked at once more
    property var next: []
    function again() { if (next.length && !ask.running) { const l = next; next = []; put(l, undefined); ask.exec(cmd("check", ...l)) } }
    function fix(topic, what) { error = ""; SetHelp.doctor.run(["fix", ...what]); mending = topic }
    property string mending: ""
    Connections { target: SetHelp.admin; function onSaid(args, d) { if (d.error) pg.error = d.error; if (pg.mending) { pg.next = [...pg.next, pg.mending]; pg.mending = ""; pg.again() } } }
    Connections { target: SetHelp.doctor; function onSaid(args, d) { if (d.error) pg.error = d.error; if (args[1] === "trash") look2.running = true; if (pg.mending && pg.asked.includes(pg.mending)) { pg.next = [...pg.next, pg.mending]; pg.again() } pg.mending = "" } }

    property var room: null        // what takes room on the disk
    Process { id: look2; command: pg.cmd("space"); stdout: StdioCollector { onStreamFinished: { try { pg.room = JSON.parse(text) } catch (e) { pg.room = [] } } } }
    property var crashes: null
    Process { id: closed; command: ["python3", "-I", Prefs.folder + "/session/crash.py", "list"]; stdout: StdioCollector { onStreamFinished: { try { pg.crashes = JSON.parse(text).list.filter(c => c.app) } catch (e) { pg.crashes = [] } } } }

    // ---- the sign says how it went
    Rectangle {
        Layout.fillWidth: true; implicitHeight: 128; radius: 18; border { width: 1; color: Qt.alpha(Theme.accent, .5) }
        gradient: Gradient { orientation: Gradient.Horizontal; GradientStop { position: 0; color: Qt.alpha(Theme.accent, .46) } GradientStop { position: 1; color: Qt.alpha(Theme.ink, .05) } }
        SystemFace { id: face; x: 18; anchors.verticalCenter: parent.verticalCenter; width: 92; height: 92; mood: pg.open.length || pg.wrong ? "busy" : "calm"; awake: true; Accessible.role: Accessible.Graphic; Accessible.name: title }
        Column {
            anchors { left: face.right; leftMargin: 20; right: every.left; rightMargin: 16; verticalCenter: parent.verticalCenter } spacing: 3
            Text { width: parent.width; color: Theme.ink; font.pixelSize: 20; font.weight: Font.DemiBold; wrapMode: Text.Wrap; maximumLineCount: 2; elide: Text.ElideRight; Accessible.role: Accessible.AlertMessage; Accessible.name: text
                text: !pg.asked.length ? T.tr("What does not work?") : pg.open.length ? T.tr("One moment, I am looking") : pg.wrong === 1 ? T.tr("I found one thing") : pg.wrong ? T.tr("I found %1 things").replace("%1", pg.wrong) : pg.unsure ? T.tr("I could not look at everything") : T.tr("I found nothing wrong") }
            Text { width: parent.width; color: Theme.dim; font.pixelSize: 13; wrapMode: Text.Wrap; maximumLineCount: 3; elide: Text.ElideRight
                text: !pg.asked.length ? T.tr("Choose it below, or let everything be checked. Only the internet check goes online, and nothing is changed without you.") : pg.open.length ? pg.topics.filter(t => pg.open.includes(t[0])).map(t => T.tr(t[2])).join(", ") : pg.wrong ? T.tr("What to do is written beside it.") : pg.unsure ? T.tr("What is missing is written below.") : T.tr("Does it still not work? Restart the program, then the computer. After that, the report helps others to help you.") }
        }
        SetPill { id: every; anchors { right: parent.right; rightMargin: 18; verticalCenter: parent.verticalCenter } text: T.tr("Check everything"); on: !pg.asked.length; usable: !ask.running; onHit: pg.look(pg.topics.map(t => t[0])) }
    }
    GridLayout {
        Layout.fillWidth: true; columns: pg.wide < 600 ? 1 : 2; columnSpacing: 10; rowSpacing: 10; uniformCellWidths: true
        Repeater {
            model: pg.topics
            SetRow {
                required property var modelData
                property bool lit: false      // the search led here, so it looks at once
                onLitChanged: if (lit && !ask.running) pg.look([modelData[0]])
                implicitHeight: 50; link: true; Accessible.role: Accessible.Button; icon: modelData[3]; text: T.tr(modelData[1]); onHit: if (!ask.running) pg.look([modelData[0]])
            }
        }
    }
    SetNote { text: T.tr(pg.error) }

    // ---- what was found
    component Sign: Rectangle {
        property string state
        implicitWidth: 24; implicitHeight: 24; radius: 12; color: state === "bad" ? Theme.bad : state === "warn" ? "#ff9a3c" : state === "ok" ? Theme.fill : Qt.alpha(Theme.ink, .16)
        Icon { visible: parent.state === "ok"; anchors.centerIn: parent; implicitSize: 13; name: "checkmark-symbolic"; dark: true }
        Text { visible: parent.state !== "ok"; anchors.centerIn: parent; text: parent.state === "info" ? "i" : parent.state === "unknown" ? "?" : "!"; color: parent.state === "bad" || parent.state === "warn" ? Theme.dark : Theme.ink; font.pixelSize: 14; font.weight: Font.Bold }
        Accessible.role: Accessible.StaticText; Accessible.name: T.tr({ ok: "Fine", info: "Good to know", warn: "Look at this", bad: "This is wrong" }[state] ?? "Not checked")
    }
    component Copy: SetPill { id: copy; property string what; property string word: T.tr("Copy"); property bool did: false; text: did ? T.tr("Copied") : word; on: did; onHit: { Quickshell.clipboardText = what; did = true; back.restart() } Timer { id: back; interval: 1800; onTriggered: copy.did = false } }
    component Paper: Rectangle {
        property alias text: words.text
        Layout.fillWidth: true; implicitHeight: words.implicitHeight + 24; radius: 14; color: Qt.alpha(Theme.ink, .06)
        TextEdit { id: words; anchors { left: parent.left; leftMargin: 16; right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter } readOnly: true; selectByMouse: true; wrapMode: TextEdit.Wrap; textFormat: TextEdit.PlainText; color: Theme.ink; selectionColor: Theme.fill; font { family: "monospace"; pixelSize: 12 } Accessible.name: text }
    }
    component Found: ColumnLayout {
        id: found; required property var modelData; property string topic
        readonly property var r: modelData
        readonly property var fix: r.fix ?? null
        Layout.fillWidth: true; spacing: 10
        RowLayout {
            spacing: 14; Layout.fillWidth: true
            Sign { state: found.r.state; Layout.alignment: Qt.AlignTop }
            ColumnLayout {
                spacing: 2; Layout.fillWidth: true
                Text { Layout.fillWidth: true; text: pg.words(found.r.text, found.r.args); color: Theme.ink; font.pixelSize: 14; wrapMode: Text.Wrap; textFormat: Text.PlainText }
                Text { Layout.fillWidth: true; visible: text !== ""; text: found.r.hint ? pg.words(found.r.hint, found.r.args) : ""; color: Theme.dim; font.pixelSize: 12; wrapMode: Text.Wrap; textFormat: Text.PlainText }
            }
            SetPill { visible: !!found.fix; Layout.maximumWidth: pg.wide * .45; clip: true; text: found.fix ? pg.words(found.fix.text, found.r.args) : ""; on: true; usable: !pg.mending && !ask.running; onHit: pg.fix(found.topic, found.fix.do) }
            SetPill { visible: !!found.r.page; readonly property string name: pg.names[found.r.page] ?? ""; text: T.tr("Show"); Accessible.name: T.tr("Show") + ": " + name; onHit: Start.go([Prefs.folder + "/bin/avela", "settings", found.r.page]) }
        }
        SetWait { visible: SetHelp.admin.working && pg.mending === found.topic && !!found.r.admin?.length; step: SetHelp.admin.step; word: T.tr("This takes a few seconds") }
        SetWays {
            visible: !!found.r.command && !SetHelp.admin.working; can: !!found.r.admin?.length; command: found.r.command ?? ""; about: !can ? "" : command.includes("timedatectl") ? T.tr("sudo means: with the rights of the administrator. timedatectl looks after the clock. set-ntp true lets it ask a clock on the internet.")
                : / (pacman|apt) /.test(command) ? SetHelp.says + " " + T.tr("&& goes on when that went well, and systemctl starts the service.") : T.tr("sudo means: with the rights of the administrator. systemctl looks after the services. enable --now starts one now, and from now on with the computer.")
            word: ({ install: T.tr("Install it now"), clock: T.tr("Set the clock") })[found.r.admin?.[0]] ?? T.tr("Start it now"); usable: !pg.mending && !ask.running; onDone: { pg.error = ""; pg.mending = found.topic; SetHelp.admin.run(found.r.admin) }
        }
    }
    readonly property var names: ({ sound: T.tr("Sound"), network: T.tr("Network"), bluetooth: "Bluetooth", screen: T.tr("Display"), printers: T.tr("Printers"), power: T.tr("Power and sleep") })
    Repeater {
        model: pg.topics.filter(t => pg.asked.includes(t[0]) && pg.got[t[0]] && !pg.well(t[0]))
        SetCard {
            id: one; required property var modelData
            icon: modelData[3]; title: T.tr(modelData[2])
            corner: SetPill { text: T.tr("Check again"); usable: !ask.running; onHit: { pg.error = ""; pg.next = [one.modelData[0]]; pg.again() } }
            Repeater { model: pg.got[one.modelData[0]] ?? []; Found { topic: one.modelData[0] } }
        }
    }
    SetCard {
        icon: "drive-harddisk"; title: T.tr("What takes the room"); visible: pg.asked.includes("disk") && !!pg.got.disk && !pg.well("disk")
        corner: SetPill { visible: pg.room === null || look2.running; text: look2.running ? T.tr("Counting") : T.tr("Show"); usable: !look2.running; onHit: look2.running = true }
        Text { visible: pg.room === null; Layout.fillWidth: true; text: T.tr("Your largest folders and what can be cleared away. Counting takes a few seconds."); color: Theme.dim; font.pixelSize: 13; wrapMode: Text.Wrap }
        Repeater {
            model: pg.room ?? []
            SetLine {
                id: big; required property var modelData
                readonly property var says: ({ folder: ["folder", modelData.name, ""], trash: ["user-trash-full", T.tr("Trash"), T.tr("What is in it is gone for good once it is emptied.")], packages: ["package-x-generic", T.tr("Kept packages"), T.tr("Installed programs, kept for going back to an older version. Pamac or a terminal can clear them.")],
                    snapshots: ["document-open-recent", T.tr("Snapshots of the system"), T.tr("They keep older versions and may take much room. The program that makes them shows how much.")] })[modelData.kind] ?? ["", "", ""]
                icon: says[0]; text: says[1]; sub: says[2]
                Text { visible: big.modelData.size > 0; text: T.here().formattedDataSize(big.modelData.size, 1, Locale.DataSizeSIFormat); color: Theme.dim; font.pixelSize: 13 }
                SetPill { visible: big.modelData.path !== ""; text: T.tr("Show"); Accessible.name: T.tr("Show") + ": " + big.text; onHit: Start.go(["xdg-open", big.modelData.path]) }
                SetSure { visible: big.modelData.kind === "trash"; word: T.tr("Empty it"); usable: !SetHelp.doctor.working; onDone: pg.fix("disk", ["trash"]) }
            }
        }
        SetNote { bad: false; text: pg.room?.length === 0 ? T.tr("Nothing large was found in your folders.") : "" }
    }
    SetCard {
        icon: "preferences-avela-doctor"; title: T.tr("Closed by themselves"); sub: T.tr("In the last seven days"); visible: (pg.crashes?.length ?? 0) > 0
        Repeater {
            model: pg.crashes ?? []
            ColumnLayout {
                id: crash; required property var modelData; property bool open: false
                readonly property var app: DesktopEntries.byId(modelData.id)
                Layout.fillWidth: true; spacing: 10
                SetLine {
                    icon: crash.app?.icon || crash.modelData.icon; text: crash.app?.name || crash.modelData.name; sub: (crash.modelData.times > 1 ? T.tr("%1 times, last").replace("%1", crash.modelData.times) + " " : "") + new Date(crash.modelData.time * 1000).toLocaleString(T.here(), "ddd d MMM, HH:mm")
                    SetPill { text: T.tr("What happened"); Accessible.name: text + ": " + (crash.app?.name || crash.modelData.name); on: crash.open; onHit: crash.open = !crash.open }
                }
                Text { visible: crash.open; Layout.fillWidth: true; text: T.tr(crash.modelData.why) + (crash.modelData.times > 2 ? " " + T.tr("An update or a restart of the computer may help.") : ""); color: Theme.ink; font.pixelSize: 13; wrapMode: Text.Wrap }
                Paper { visible: crash.open; text: crash.modelData.details.split("\n").slice(0, 16).join("\n") }
                Copy { visible: crash.open; word: T.tr("Copy details"); what: crash.modelData.details }
            }
        }
    }
    SetCard {
        icon: "checkmark"; title: T.tr("This is fine"); visible: rest.count > 0
        Repeater {
            id: rest; model: pg.topics.filter(t => pg.asked.includes(t[0]) && pg.well(t[0]))
            SetRow { required property var modelData; readonly property var first: pg.got[modelData[0]]?.find(r => r.state === "ok") ?? pg.got[modelData[0]]?.[0]; link: true; Accessible.role: Accessible.Button; icon: modelData[3]; text: T.tr(modelData[2]); sub: first ? pg.words(first.text, first.args) : ""; onHit: if (!ask.running) pg.look([modelData[0]]) }
        }
    }

    // ---- to show to others
    property bool report: false
    property var facts: []
    Process { running: true; command: ["python3", "-I", SetKde.helper, "info"]; stdout: StdioCollector { onStreamFinished: { try { pg.facts = JSON.parse(text).filter(x => x[1] && x[0] !== "Computer" && x[0] !== "Uptime") } catch (e) {} } } }
    readonly property string paper: !report ? "" : ["Avela", ...facts.map(f => T.tr(f[0]) + ": " + f[1]), ...[].concat(...topics.filter(t => got[t[0]]).map(t => ["", T.tr(t[2]), ...got[t[0]].map(r => ({ ok: "[+] ", info: "[i] ", warn: "[!] ", bad: "[X] " }[r.state] ?? "[?] ") + words(r.text, r.private ? r.args.map(a => /^\d+$/.test(a) ? a : "…") : r.args))])), ...(crashes?.length && got.programs ? ["", ...crashes.map(c => c.name + " (" + c.times + ")")] : [])].join("\n")
    SetCard {
        icon: "tools-report-bug"; title: T.tr("Ask someone for help"); sub: T.tr("A report to paste into a forum or a message"); visible: pg.asked.length > 0 && !pg.open.length
        corner: SetPill { text: pg.report ? T.tr("Close") : T.tr("Show the report"); on: pg.report; onHit: pg.report = !pg.report }
        Text { visible: pg.report; Layout.fillWidth: true; text: T.tr("Your name, your networks and the names of your devices are left out. Read it before you send it."); color: Theme.dim; font.pixelSize: 13; wrapMode: Text.Wrap }
        Paper { visible: pg.report; text: pg.paper }
        Copy { visible: pg.report; word: T.tr("Copy report"); what: pg.paper }
    }
    SetCard {
        id: fault; property bool open: false; property string facts
        icon: "tools-report-bug"; title: T.tr("Report a fault"); sub: T.tr("To the people who make Avela")
        corner: SetPill { text: T.tr("Open the page"); on: true; onHit: Start.go(["xdg-open", "https://github.com/kalachbeg/avela-shell/issues/new"]) }
        Text { Layout.fillWidth: true; text: T.tr("Avela is young, and faults can happen. The page opens in your browser: write what you did and what happened, an idea is welcome too. You need a free account at GitHub. Nothing is sent by itself."); color: Theme.dim; font.pixelSize: 13; wrapMode: Text.Wrap }
        SetLine { text: T.tr("Useful facts"); sub: T.tr("Versions and the graphics driver, without your name and your files. Copy them and paste them there.")
            SetPill { text: fault.open ? T.tr("Hide") : T.tr("Show"); Accessible.name: text + ": " + T.tr("Useful facts"); on: fault.open; onHit: { fault.open = !fault.open; if (fault.open && !fault.facts) tell.running = true } } }
        Process { id: tell; command: ["python3", "-I", Prefs.folder + "/session/commands.py", "facts"]; stdout: StdioCollector { onStreamFinished: fault.facts = text.trim() } }
        Paper { visible: fault.open && fault.facts !== ""; text: fault.facts }
        Copy { visible: fault.open && fault.facts !== ""; word: T.tr("Copy the facts"); what: fault.facts }
    }
}
