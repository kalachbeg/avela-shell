import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "I18n.js" as T

// What is waiting to be installed, one button for all of it, and the way back.
SetPage {
    id: pg
    property var d: ({ time: 0, packages: [], flatpaks: [], aur: [], firmware: [], news: [], missed: [], error: "" })
    property var s: ({ pacman: true, tool: true, root: true, helper: "", history: [], restart: [], stale: [], way: { snapshots: false, menu: "", home: false, form: 0 } })
    property bool known: false
    property bool all: true           // also the parts nobody knows by name
    property bool log: false
    property string error: ""
    property real back: 0             // the update whose way back is explained
    readonly property var help: SetHelp.updates
    readonly property bool looking: help.now?.[0][0] === "check"
    readonly property bool apps: help.now?.[0][0] === "flatpak" || help.queue.some(q => q[0][0] === "flatpak")      // Flatpak programs are being installed
    readonly property int waiting: d.packages.length + d.flatpaks.length
    readonly property bool busy: job.running || apps
    readonly property var agree: job.result?.kind === "agree" ? job.result.detail.map(w => w.split(":")) : []
    readonly property bool failed: !!job.result && job.result.result === "failed" && !agree.length
    readonly property var here: T.here()
    function day(t) { const w = new Date(t * 1000); return here.toString(w, "ddd d. MMM") + " " + here.toString(w, here.timeFormat(Locale.ShortFormat)) }
    function look(what) { help.run([what]) }
    property bool sure: false         // the list was seen, the last question is on the screen
    property bool then: false         // ask it once the list is fresh
    readonly property var lost: (d.missed ?? []).map(k => ({ packages: T.tr("the packages of your system"), flatpaks: T.tr("Flatpak programs"), aur: T.tr("packages from the AUR"), firmware: T.tr("firmware") })[k])
    readonly property bool unsure: (d.missed ?? []).some(k => k !== "firmware")
    // you say yes to a list that is fresh, never to one from this morning
    function ask() { error = ""; if (Date.now() / 1000 - d.time < 900 && !unsure) sure = true; else { then = true; look("check") } }
    property bool also: false         // the Flatpak programs too, once the password was right
    property var agreed: []           // what you said yes to stays agreed: conflicts are only known after the replacements
    function install(words) { error = ""; sure = false; agreed = words = [...new Set([...agreed, ...words])]; if (d.packages.length && job.there) { also = d.flatpaks.length > 0; job.start(words) } else if (d.flatpaks.length) look("flatpak") }
    function tell() { Quickshell.execDetached(["quickshell", "ipc", "-p", Prefs.folder + "/desktop/shell.qml", "call", "updates", "look"]) }
    Component.onCompleted: { look("state"); look("refresh") }
    Connections {
        target: pg.help
        function onSaid(args, a) {
            if (args[0] === "state") { if (a.way) { pg.s = a; pg.known = true } return }
            if (args[0] === "flatpak") { if (a.error) pg.error = T.tr("Some of the Flatpak programs could not be updated. Try again later."); pg.look("refresh"); pg.tell(); return }
            if (a.time !== undefined || a.error) pg.d = Object.assign({ time: 0, packages: [], flatpaks: [], aur: [], firmware: [], news: [], missed: [], error: "" }, a)
            if (args[0] === "check") { pg.tell(); if (pg.then) { pg.then = false; pg.sure = pg.waiting > 0 && !pg.d.error } }
        }
    }
    property string wrong: ""         // the part of the administrator could not be set up
    Connections { target: SetHelp.admin; function onSaid(args, a) { pg.wrong = a.error ?? ""; job.seek(); pg.look("state") } }
    PackageJob {
        id: job; kind: "update"
        onRunningChanged: if (running) { pg.tell(); if (pg.also) { pg.also = false; pg.look("flatpak") } }
        onDone: state => { if (state.result !== "failed") pg.agreed = []; pg.look("state"); pg.look("refresh"); pg.tell() }
    }

    // ---- a box with something to type
    component Command: SetCommand { hint: "" }
    component Words: Text { visible: text !== ""; Layout.fillWidth: true; wrapMode: Text.Wrap; textFormat: Text.PlainText; color: Theme.ink; font.pixelSize: 13; lineHeight: 1.2; Accessible.role: Accessible.StaticText; Accessible.name: text }

    // ---- how it stands, and the one button
    Rectangle {
        Layout.fillWidth: true; implicitHeight: Math.max(148, told.implicitHeight + 36); radius: 18; border { width: 1; color: Qt.alpha(Theme.accent, .5) }
        gradient: Gradient { orientation: Gradient.Horizontal; GradientStop { position: 0; color: Qt.alpha(Theme.accent, .46) } GradientStop { position: 1; color: Qt.alpha(Theme.ink, .05) } }
        SystemFace { id: face; x: 18; anchors.verticalCenter: parent.verticalCenter; width: 112; height: 112; mood: pg.busy ? "busy" : "calm"; awake: true; Accessible.role: Accessible.Graphic; Accessible.name: title }
        Column {
            id: told; anchors { left: face.right; leftMargin: 20; right: parent.right; rightMargin: 20; verticalCenter: parent.verticalCenter } spacing: 4
            Text {
                width: parent.width; wrapMode: Text.Wrap; textFormat: Text.PlainText; color: Theme.ink; font.pixelSize: 24; font.weight: Font.DemiBold; Accessible.role: Accessible.StaticText; Accessible.name: text
                text: job.asking || job.running ? job.step || T.tr("Installing") : pg.apps ? T.tr("Installing") : pg.looking ? T.tr("Looking for updates") : pg.failed ? job.words(job.result)[0] : job.result && !pg.agree.length ? T.tr("The updates are installed")
                    : pg.waiting ? pg.waiting === 1 ? T.tr("One update is waiting") : T.tr("%1 updates are waiting").replace("%1", pg.waiting) : pg.unsure ? T.tr("Not everything could be checked") : !pg.d.time ? T.tr("Not looked yet")
                    : Date.now() / 1000 - pg.d.time > 86400 ? T.tr("Nothing was waiting at the last look") : pg.d.aur.length ? T.tr("Up to date, except for packages from the AUR") : T.tr("Everything is up to date")
            }
            Text {
                width: parent.width; wrapMode: Text.Wrap; textFormat: Text.PlainText; color: Theme.dim; font.pixelSize: 13; visible: text !== ""; Accessible.role: Accessible.StaticText; Accessible.name: text
                readonly property real size: pg.d.packages.reduce((a, p) => a + p.size, 0)
                text: job.running ? [job.state.total && ["download", "install", "finish"].includes(job.state.phase) ? job.state.done + " " + T.tr("of") + " " + job.state.total : "", job.state.name ?? ""].filter(t => t).join(" · ") || T.tr("This takes a few seconds")
                    : pg.busy || job.asking || pg.looking ? "" : pg.failed ? job.result.changed ? T.tr("It stopped in the middle.") : T.tr("Your system is as it was.")
                    : pg.waiting ? [size ? T.tr("%1 to download").replace("%1", job.amount(size)) : "", pg.known && pg.d.packages.length ? pg.s.way.snapshots ? T.tr("a snapshot is made first") : T.tr("without a way back: this computer makes no snapshots") : ""].filter(t => t).join(" · ")
                    : ""
            }
            Text {
                width: parent.width; wrapMode: Text.Wrap; textFormat: Text.PlainText; color: Theme.dim; font.pixelSize: 12; visible: text !== ""; Accessible.role: Accessible.StaticText; Accessible.name: text
                text: pg.busy || job.asking || pg.looking ? "" : pg.d.time ? T.tr("Last checked:") + " " + pg.day(pg.d.time) : ""
            }
            Rectangle {      // how far
                visible: pg.busy; width: parent.width; height: 6; radius: 3; color: Qt.alpha(Theme.ink, .12)
                readonly property real part: job.state.done / (job.state.total || 1)
                readonly property real far: !job.running ? 1 : ({ check: .01, lists: .03, download: .05 + .45 * part, snapshot: .52, install: .55 + .35 * part, finish: .9 + .1 * part })[job.state.phase] ?? .01
                Rectangle { width: Math.max(6, parent.width * parent.far); height: 6; radius: 3; color: Theme.fill; Behavior on width { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } } }
            }
            Text { visible: job.running; width: parent.width; wrapMode: Text.Wrap; color: Theme.dim; font.pixelSize: 12; text: T.tr("You can go on working and close this window. Please do not switch off the computer.") }
            Row {
                topPadding: 6; spacing: 8; visible: !pg.busy
                SetPill { visible: pg.waiting > 0 && !pg.failed && !pg.agree.length && !pg.sure && (!!pg.d.flatpaks.length || job.there); on: true; usable: !job.asking && !pg.looking; text: T.tr("Install…"); onHit: pg.ask() }
                SetPill { visible: pg.failed; on: true; usable: !job.asking && !pg.looking; text: T.tr("Try again"); onHit: { if (Date.now() / 1000 - pg.d.time < 900) pg.install([]); else { job.forget(); pg.agreed = []; pg.ask() } } }
                SetPill { visible: !pg.failed; on: !pg.waiting; usable: !pg.looking && !job.asking; text: T.tr("Check now"); onHit: { pg.sure = false; job.forget(); pg.agreed = []; pg.look("check") } }
                SetPill { visible: !!job.result; text: pg.log ? T.tr("Hide details") : T.tr("Show details"); on: pg.log && !pg.failed; onHit: pg.log = !pg.log }
            }
            Row { topPadding: 6; visible: job.running; SetPill { text: pg.log ? T.tr("Hide details") : T.tr("Show details"); onHit: pg.log = !pg.log } }
        }
    }
    SetNote { text: job.error || pg.error || (pg.busy || pg.looking ? "" : pg.d.error === "no-tool" ? T.tr("The program checkupdates is missing. It comes with the package pacman-contrib.") : pg.lost.length ? T.tr("Could not be checked:") + " " + pg.lost.join(", ") + ". " + T.tr("What is listed for them may be old. Check the network and try again.") : "") }
    SetNote { bad: false; text: job.refused ? T.tr("The password was not given, so nothing was changed.") : "" }

    SetCard {      // Debian, Ubuntu, Fedora ...: their own program does it, with the same password window
        id: other; visible: pg.known && !pg.s.pacman
        readonly property var app: { DesktopEntries.applications.values; return ["org.kde.discover", "org.gnome.Software", "update-manager"].map(i => DesktopEntries.byId(i)).find(a => a) ?? null }
        SetLine { icon: "system-software-update"; text: T.tr("Updates of the system"); sub: other.app ? T.tr("%1 looks for them and installs them. What is listed here are the Flatpak programs.").replace("%1", other.app.name) : T.tr("They come with the program your system brought along for it.")
            SetPill { visible: other.app !== null; on: true; text: T.tr("Show updates"); onHit: if (other.app.id === "org.kde.discover") Start.go(["plasma-discover", "--mode", "update"]); else Start.app(other.app) } }
    }
    SetCard {
        icon: "dialog-question"; title: pg.waiting === 1 ? T.tr("Install this update?") : T.tr("Install these %1 updates?").replace("%1", pg.waiting); visible: pg.sure && pg.waiting > 0 && !pg.busy && !pg.looking
        Words { text: T.tr("The list is below. Nothing has been downloaded or changed yet. If something newer appears on the servers in the meantime, it comes along.") }
        Row { spacing: 8
            SetPill { on: true; usable: !job.asking; text: T.tr("Yes, install"); onHit: pg.install([]) }
            SetPill { usable: !job.asking; text: T.tr("Not now"); onHit: pg.sure = false } }
    }

    // ---- the question that comes once
    SetCard {
        icon: "system-software-update"; title: T.tr("May Avela look for updates by itself?"); visible: Prefs.ready && Prefs.updates === ""
        Words { visible: !pg.s.pacman; text: T.tr("Then it asks a few times a day whether there is something new for your Flatpak programs. The servers see the address of your network, but no names, files or settings of yours. Nothing is installed without you.") }
        Words { visible: pg.s.pacman; text: T.tr("Then it asks the servers of your system a few times a day whether there is something new, also for Flatpak programs and packages from the AUR, and reads the news of Arch Linux. The servers see the address of your network and the names of your AUR packages, but no names, files or settings of yours. Nothing is installed without you.") }
        Row { spacing: 8
            SetPill { on: true; text: T.tr("Yes, look by itself"); onHit: { Prefs.set("updates", "on"); pg.look("check") } }
            SetPill { text: T.tr("Only when I ask"); onHit: Prefs.set("updates", "off") } }
    }

    // ---- what went wrong, in words
    SetCard {
        icon: "dialog-warning"; title: T.tr("What you can do"); visible: pg.failed && !pg.busy
        Words { text: pg.failed ? job.words(job.result)[1] : "" }
        Command { text: pg.failed ? job.words(job.result)[2] : "" }
        Words { visible: pg.failed && ["depends", "skip", "question", "protected"].includes(job.result.kind) && text !== ""; color: Theme.dim; font.pixelSize: 12; text: pg.failed ? job.result.detail.join("\n") : "" }
        Words { visible: pg.failed && job.result.changed; text: T.tr("Some packages are new and some are still old. Do not restart yet: try again first. If that does not help, use the way back below.") }
    }
    SetCard {
        icon: "dialog-question"; title: T.tr("Something is thrown out for this"); sub: T.tr("Nothing has been changed yet"); visible: pg.agree.length > 0 && !pg.busy
        Repeater { model: pg.agree; SetLine { required property var modelData; text: modelData[1] + "  →  " + modelData[2]; sub: modelData[0] === "replace" ? T.tr("The makers of your system replace the first one with the second one.") : T.tr("The two cannot be installed together. The first one is removed, which may take away something you use.") } }
        Row { spacing: 8
            SetPill { on: true; usable: !job.asking; text: T.tr("Agree and install"); onHit: pg.install(job.result.detail) }
            SetPill { text: T.tr("Not now"); onHit: { job.forget(); pg.agreed = [] } } }
    }
    SetCard {
        icon: "dialog-warning"; title: T.tr("Not everything went well"); visible: !!job.result && (job.result.trouble ?? []).length > 0 && !pg.busy
        Words { text: T.tr("The packages are installed, but one of the last steps failed. If it is about the start files, do not restart before it is solved:") }
        Words { color: Theme.dim; font { family: "monospace"; pixelSize: 12 } text: (job.result?.trouble ?? []).join("\n") }
    }
    SetCard {
        icon: "system-reboot"; title: T.tr("A restart is recommended"); visible: pg.s.restart.length > 0 && !pg.busy && !pg.failed
        sub: pg.s.restart.map(k => ({ kernel: T.tr("Kernel"), graphics: T.tr("Graphics driver"), kde: "KDE Plasma", core: T.tr("Foundation of the system") })[k]).join(", ")
        corner: SetPill { text: T.tr("Restart…"); onHit: Quickshell.execDetached(["busctl", "--user", "call", "org.kde.LogoutPrompt", "/LogoutPrompt", "org.kde.LogoutPrompt", "promptReboot"]) }
        Words { text: T.tr("The new versions are used after that. Until then everything goes on as before.") }
    }
    SetCard {
        icon: "preferences-desktop-effects"; title: T.tr("A window effect may have to be built again"); visible: pg.s.stale.length > 0 && !!pg.s.helper && !pg.busy
        Words { text: T.tr("It was made for the KDE Plasma from before. If the blur is missing after the restart, type this in a terminal:") }
        Command { text: pg.s.helper + " -S --rebuild " + pg.s.stale.join(" ") }
    }
    SetCard {
        icon: "utilities-terminal"; title: T.tr("Details"); visible: pg.log && (job.running || !!job.result)
        Rectangle {
            Layout.fillWidth: true; implicitHeight: 260; radius: 14; color: Qt.alpha(Theme.ink, .05)
            Flickable {
                id: paper; anchors { fill: parent; margins: 12 } clip: true; contentHeight: lines.implicitHeight; boundsBehavior: Flickable.StopAtBounds
                TextEdit { id: lines; width: parent.width; readOnly: true; selectByMouse: true; wrapMode: TextEdit.Wrap; textFormat: TextEdit.PlainText; color: Theme.dim; selectionColor: Theme.fill; font { family: "monospace"; pixelSize: 11 } Accessible.name: T.tr("Details") }
            }
        }
        Timer { interval: 1000; repeat: true; triggeredOnStart: true; running: pg.log && (job.running || !!job.result && !lines.text); onTriggered: tail.running = true }
        Connections { target: job; function onDone() { tail.running = true } }
        Process { id: tail; command: ["tail", "-c", "30000", job.base + "/var/log/avela-packages/last.log"]; stdout: StdioCollector { onStreamFinished: if (text !== lines.text) { const end = paper.contentY >= paper.contentHeight - paper.height - 20; lines.text = text; if (end) paper.contentY = Math.max(0, paper.contentHeight - paper.height) } } }
    }

    SetCard {      // the part that needs root is not there
        icon: "preferences-desktop-user-password"; title: T.tr("Installing is not set up yet"); visible: pg.known && pg.s.pacman && !pg.s.root && pg.d.packages.length > 0
        Words { text: T.tr("Avela can show you the updates. To install them it needs a small part that belongs to the administrator.") }
        SetNote { text: T.tr(pg.wrong) }
        SetWait { visible: SetHelp.admin.working; step: SetHelp.admin.step; word: T.tr("This takes a few seconds") }
        SetWays { visible: !SetHelp.admin.working; word: T.tr("Set it up"); command: Prefs.folder + "/session/part.sh add updates"; about: T.tr("part.sh gives the administrator a copy of two files and puts them where nobody else can change them. sudo asks for your password first."); onDone: { pg.wrong = ""; SetHelp.admin.run(["add", "updates"]) } }
    }
    SetCard {
        icon: "view-pim-news"; title: T.tr("News about updates"); sub: T.tr("From archlinux.org, in English. Read it before you install."); visible: (pg.d.news ?? []).length > 0 && !pg.busy
        Repeater { model: pg.d.news ?? []; ColumnLayout {
            id: item; required property var modelData; Layout.fillWidth: true; spacing: 3
            Words { text: item.modelData.title; font.weight: Font.DemiBold }
            Words { text: item.modelData.text; color: Theme.dim; font.pixelSize: 12 }
            SetPill { visible: item.modelData.link !== ""; text: T.tr("Read more"); Accessible.name: T.tr("Read more") + ": " + item.modelData.title; onHit: Qt.openUrlExternally(item.modelData.link) } } }
    }

    // ---- what is waiting
    component Entry: RowLayout {
        id: en; property string icon; property string text; property string sub; property string note
        Layout.fillWidth: true; spacing: 12
        SetFace { icon: en.icon } SetLine { text: en.text; sub: en.sub; Text { visible: en.note !== ""; text: en.note; color: Theme.dim; font.pixelSize: 12 } }
    }
    SetCard {
        id: waits; icon: "package-x-generic"; title: T.tr("Waiting"); sub: T.tr("The signatures are checked before anything is installed"); visible: pg.waiting > 0
        readonly property var seen: pg.d.packages.filter(p => p.kind || p.title)
        readonly property var rest: pg.d.packages.filter(p => !p.kind && !p.title)
        readonly property var says: ({ kernel: T.tr("Kernel, the heart of the system"), graphics: T.tr("Graphics driver"), kde: T.tr("The desktop"), core: T.tr("Foundation of the system") })
        Repeater { model: waits.seen; Entry { required property var modelData
            icon: modelData.icon || ({ kernel: "cpu", graphics: "video-card", kde: "plasma", core: "applications-system" })[modelData.kind] || "package-x-generic"; text: modelData.title || modelData.name
            sub: [waits.says[modelData.kind] ?? "", modelData.old ? modelData.old + "  →  " + modelData.new : T.tr("New")].filter(t => t).join(" · "); note: modelData.size ? job.amount(modelData.size) : "" } }
        Repeater { model: pg.d.flatpaks; Entry { required property var modelData; icon: modelData.id; text: modelData.title; sub: "Flatpak · " + (modelData.old && modelData.new && modelData.old !== modelData.new ? modelData.old + "  →  " + modelData.new : (modelData.new ? modelData.new + ", " : "") + T.tr("built anew")); note: modelData.size ?? "" } }
        RowLayout { visible: waits.rest.length > 0; Layout.fillWidth: true; spacing: 12
            SetFace { icon: "folder-extension" }
            SetLine { text: T.tr("%1 parts behind them").replace("%1", waits.rest.length); sub: T.tr("Libraries and tools that programs share"); SetPill { text: pg.all ? T.tr("Hide") : T.tr("Show"); Accessible.name: text + ": " + waits.rest.length; onHit: pg.all = !pg.all } } }
        Words { visible: pg.all && waits.rest.length > 0; color: Theme.dim; font.pixelSize: 12; text: pg.all ? waits.rest.map(p => p.name + "  " + (p.old ? p.old + " → " + p.new : p.new + ", " + T.tr("New")) + (p.size ? "  ·  " + job.amount(p.size) : "")).join("\n") : "" }
    }
    SetCard {
        icon: "package-x-generic"; title: T.tr("From the AUR"); sub: T.tr("Made by users and built on your computer"); visible: pg.d.aur.length > 0
        Words { text: pg.d.aur.map(p => `${p.name}  ${p.old} → ${p.new}`).join("\n") }
        Words { color: Theme.dim; font.pixelSize: 12; text: T.tr("Avela does not install these by itself. Do it after the other updates, in a terminal:") }
        Command { text: pg.s.helper ? pg.s.helper + " -Sua" : "" }
    }
    SetCard {
        icon: "preferences-avela-about"; title: T.tr("Firmware"); sub: T.tr("Software inside your devices"); visible: pg.d.firmware.length > 0
        Words { text: pg.d.firmware.map(p => `${p.title}  ${p.new}`).join("\n") }
        SetLine { visible: DesktopEntries.byId("org.kde.discover") !== null; text: T.tr("Install it when the computer has power and time"); SetPill { text: T.tr("Open the store"); onHit: Start.go(["plasma-discover", "--mode", "update"]) } }
        Words { color: Theme.dim; font.pixelSize: 12; text: T.tr("Or in a terminal:") }
        Command { text: "fwupdmgr update" }
    }

    // ---- the way back
    SetCard {
        icon: "edit-undo"; title: T.tr("Go back"); sub: T.tr("When something does not work after an update"); visible: pg.known && pg.s.history.length > 0
        Words { visible: !pg.s.way.snapshots; text: T.tr("This computer makes no snapshots before updates, so there is no way back with one button. It would need the disk format Btrfs and the program Snapper.") }
        Repeater {
            model: pg.s.history
            ColumnLayout {
                id: past; required property var modelData; readonly property bool open: pg.back === modelData.time; readonly property var way: pg.s.way
                Layout.fillWidth: true; spacing: 10
                RowLayout { Layout.fillWidth: true; spacing: 12
                    SetFace { icon: "document-open-recent"; lively: past.open }
                    SetLine { text: pg.day(past.modelData.time)
                        sub: (past.modelData.count === 1 ? T.tr("One package") : T.tr("%1 packages").replace("%1", past.modelData.count)) + (past.modelData.complete ? "" : " · " + T.tr("it was interrupted")) + (past.modelData.gone && past.way.snapshots ? " · " + T.tr("too old to go back to") : "") + ": " + past.modelData.changes.slice(0, 4).map(c => c[0]).join(", ")
                        SetPill { text: past.open ? T.tr("Close") : T.tr("Details"); Accessible.name: text + ": " + pg.day(past.modelData.time); on: past.open; onHit: pg.back = past.open ? 0 : past.modelData.time } } }
                ColumnLayout { visible: past.open; Layout.fillWidth: true; Layout.leftMargin: 56; spacing: 8
                    Words { visible: past.way.snapshots && !past.modelData.gone; font.weight: Font.DemiBold; text: T.tr("Back to the time before this update") }
                    Words { visible: past.way.snapshots && !past.modelData.gone
                        text: past.way.home ? T.tr("The system becomes what it was then. Careful: on this computer your own files lie in the same place, so they would go back too. Copy what is new to another disk first.") : T.tr("The system and its programs become what they were then. Your own files and settings stay as they are now.") }
                    Words { visible: past.way.snapshots && !past.modelData.gone && past.way.menu !== ""
                        // the names in the start menu, as limine-snapper-sync writes them
                        readonly property string time: Qt.formatDateTime(new Date(past.modelData.time * 1000), "yyyy-MM-dd hh:mm")
                        readonly property string label: past.way.menu === "limine" ? [`ID=${past.modelData.snapshot} ${time}`, `${past.modelData.snapshot}│${time}`, `${past.modelData.snapshot} │ ${time}`, `${time}│${past.modelData.snapshot}`, `${time} │ ${past.modelData.snapshot}`, time, past.modelData.snapshot, past.modelData.snapshot, time, ""][past.way.form] || time : time
                        text: [T.tr("1. Restart the computer. In the start menu, before the system starts, open Snapshots with the arrow keys and Enter."), T.tr("2. Choose the entry %1. The seconds may differ a little.").replace("%1", label), T.tr("3. Look around whether everything works. So far nothing is changed: after another restart you are back in the present."),
                            past.way.menu === "limine" ? T.tr("4. To stay there, choose Restore now in the message that appears, and pick the same entry.") : T.tr("4. To stay there for good, ask someone who knows Btrfs, or use the program Btrfs Assistant.")].join("\n") }
                    Words { visible: past.way.snapshots && !past.modelData.gone && past.way.menu === ""; text: T.tr("Snapshot %1 was made before it. Your start menu does not show snapshots; the program Btrfs Assistant can bring it back.").replace("%1", past.modelData.snapshot) }
                    Words { visible: past.modelData.gone && past.way.snapshots; text: T.tr("Its snapshot has probably been cleared away, because only the newest %1 are kept.").replace("%1", past.way.keeps) }
                    Words { color: Theme.dim; font.pixelSize: 12; text: past.open ? past.modelData.changes.map(c => c[1] && c[2] ? `${c[0]}  ${c[1]} → ${c[2]}` : c[2] ? `${c[0]}  ${T.tr("New")}` : `${c[0]}  ${T.tr("Removed")}`).join("\n") + (past.modelData.count > past.modelData.changes.length ? "\n" + T.tr("%1 more").replace("%1", past.modelData.count - past.modelData.changes.length) : "") : "" }
                }
            }
        }
    }
    SetCard {
        SetLine { visible: Prefs.updates !== ""; text: T.tr("Look for updates by itself"); sub: T.tr("A few times a day, not on a connection you pay for by amount. A small sign in the bar tells you."); SetSwitch { name: parent.parent.text; on: Prefs.updates === "on"; onHit: Prefs.set("updates", on ? "off" : "on") } }
        visible: Prefs.updates !== ""
    }
}
