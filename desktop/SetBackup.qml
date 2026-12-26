import QtQuick
import QtQuick.Dialogs
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "I18n.js" as T

// Backups of the personal folder. session/backup.py does the work; it goes on when this window is closed.
SetPage {
    id: pg
    property var d: ({ disks: [], place: null, job: {}, last: null, missed: [], error: "", out: [], remind: "month", auto: false, old: "thin", full: false })
    property bool known: false
    property string error: ""
    property bool choosing: false      // another place
    property var sets: null            // the backups there; null: not read yet
    property var inside: null          // the one that is open: { set, name, when, folder, files, more }
    property var picked: ({})          // path -> true
    property var older: null           // { path, versions }
    property bool pieces: false        // which files could not be read
    property bool every: false         // more than the first backups
    readonly property var help: SetHelp.backup
    readonly property var job: d.job ?? {}
    readonly property bool busy: job.pid !== undefined || job.ended === 0
    readonly property bool there: !!d.place?.there
    readonly property var sizes: SetHelp.sizes
    readonly property var parts: [["cache", T.tr("Temporary files of programs"), T.tr("They are made again when they are needed")], ["trash", T.tr("Trash"), T.tr("What you have thrown away")],
        ["steam", T.tr("Games from Steam"), T.tr("They can be downloaded again")], ["machines", T.tr("Virtual machines"), T.tr("Often very large. Leave them in if you need them")]]
    readonly property real amount: { if (!sizes) return -1; let n = sizes.whole; for (const x of d.out) n -= sizes.parts[x] ?? sizes.own[x] ?? 0; return Math.max(0, n) }
    readonly property var words: ({
        none: T.tr("Choose where the backup goes first."), gone: T.tr("The disk is not connected, or it was pulled out. What was complete stays complete."), full: T.tr("There is not enough room on the disk. Delete older backups below, or choose a larger disk."), locked: T.tr("The disk is locked. Open it in Dolphin with its password first."),
        readonly: T.tr("Nothing can be written to this disk."), stopped: T.tr("The backup was stopped. The next one goes on from there."), broken: T.tr("The last backup was interrupted. The next one goes on from there."), busy: T.tr("Another backup is still at work."), inuse: T.tr("The disk is still in use. Close what is open on it and try again."),
        other: T.tr("Another computer or another installation went on with these backups. They stay as they are; begin your own beside them."),
        "new": T.tr("Your earlier backups are not on this disk any more. Is it the right one?"), strange: T.tr("Something on the disk is not as Avela left it, so nothing was touched."), unsafe: T.tr("This was not deleted, because something about it looks unusual."),
        verify: T.tr("The check found a difference, so this backup does not count. Please try again."), outside: T.tr("Only files from your personal folder are in the backups.") })
    function say(w) { return w ? words[w] ?? T.tr("That did not work.") : "" }
    function act(...args) { error = ""; help.run(args); if (["start", "check", "forget"].includes(args[0])) show(mine, true) }
    function option(name, v, text) { d = Object.assign({}, d, { [name]: v }); act("option", name, text) }
    function size(n) { return Qt.locale().formattedDataSize(n, n < 1e9 ? 0 : 1, Locale.DataSizeTraditionalFormat) }
    function day(s) {
        const t = new Date(s * 1000), now = new Date(), at = t.toLocaleTimeString(Qt.locale(), Locale.ShortFormat), ago = Math.round((new Date(now.getFullYear(), now.getMonth(), now.getDate()) - new Date(t.getFullYear(), t.getMonth(), t.getDate())) / 864e5)
        return (ago === 0 ? T.tr("Today") : ago === 1 ? T.tr("Yesterday") : t.toLocaleDateString(Qt.locale(), Locale.LongFormat)) + ", " + at
    }
    function local(url) { return decodeURIComponent(url.toString().replace("file://", "")) }
    function look() { if (there) help.run(["list"]); else { sets = null; inside = null } }
    function enter(set, name, when, folder) { inside = { set, name, when, folder, files: null, more: 0 }; if (!folder) picked = {}; find.text = ""; error = ""; help.run(["browse", set, name, folder]) }
    function bring(how, set, name, paths) { error = ""; help.run(["bring", how, set, name], JSON.stringify({ paths, word: [T.tr("backup"), T.tr("before restoring")] })); show(mine, true) }
    function measure() { if (!SetHelp.measure.now) SetHelp.measure.run(["sizes"]) }
    Component.onCompleted: if (!sizes) measure()
    onThereChanged: look()
    readonly property string ended: (job.what ?? "") + (job.ended ?? "")
    onEndedChanged: if (job.ended) look()
    Process {
        running: true; command: ["python3", "-I", Prefs.folder + "/session/backup.py", "follow"]
        stdout: SplitParser { onRead: line => { try { pg.d = JSON.parse(line); pg.known = true } catch (e) {} } }
    }
    Connections {
        target: pg.help
        function onSaid(args, d) {
            if (d.error) pg.error = d.error
            if (args[0] === "list") pg.sets = d.sets ?? []
            else if (args[0] === "browse" && pg.inside && args[1] === pg.inside.set && args[2] === pg.inside.name && args[3] === pg.inside.folder) { if (d.files) pg.inside = Object.assign({}, pg.inside, d); else pg.inside = null }
            else if (args[0] === "versions" && d.versions) pg.older = d
            else if (args[0] === "place" && !d.error) { pg.choosing = false; pg.inside = null; pg.older = null; pg.look() }
            else if (args[0] === "option" && args[1] === "out" && d.error) pg.error = d.error
        }
    }
    FolderDialog { id: where; title: T.tr("Choose a folder for the backups"); onAccepted: pg.act("place", "folder", pg.local(selectedFolder)) }
    FolderDialog {
        id: skip; title: T.tr("Choose a folder that stays out"); currentFolder: "file://" + Quickshell.env("HOME")
        onAccepted: { const p = pg.local(selectedFolder).replace(/\/+$/, ""), h = Quickshell.env("HOME") + "/"; if (!p.startsWith(h)) pg.error = "outside"; else if (!pg.d.out.includes(p.slice(h.length - 1))) { pg.option("out", [...pg.d.out, p.slice(h.length - 1)], JSON.stringify([...pg.d.out, p.slice(h.length - 1)])); pg.measure() } }
    }
    FileDialog { id: which; title: T.tr("Choose a file"); currentFolder: "file://" + Quickshell.env("HOME"); onAccepted: pg.act("versions", pg.local(selectedFile)) }

    SetNote { text: pg.say(pg.error) }

    // ---- the last one, and the next
    SetCard {
        visible: pg.known && !pg.d.place && !pg.choosing
        SetEmpty {
            icon: "preferences-system-backup"; title: T.tr("No backup yet"); text: T.tr("A disk can break and a computer can be lost. Connect an external disk or a large USB stick, and Avela keeps a second copy of your files there.")
        }
    }
    SetCard {
        id: mine; icon: "preferences-system-backup"; title: T.tr("Your backup"); visible: !!pg.d.place
        corner: [SetPill { visible: pg.busy; text: T.tr("Stop"); usable: pg.job.pid !== undefined; onHit: pg.act("stop") }, SetPill { visible: !pg.busy; text: T.tr("Back up now"); on: true; usable: (pg.there || !!pg.d.place?.near) && !pg.help.working; onHit: pg.act("start") }]
        RowLayout {
            visible: !pg.busy; spacing: 12
            SetFace { icon: pg.d.last ? "emblem-success" : "preferences-system-backup"; lively: !!pg.d.last }
            SetLine {
                text: pg.d.last ? T.tr("Last backup") + ": " + pg.day(pg.d.last.when) : T.tr("There is no complete backup yet")
                sub: pg.d.last ? T.tr("%1 files, %2").replace("%1", Number(pg.d.last.files).toLocaleString(Qt.locale(), "f", 0)).replace("%2", pg.size(pg.d.last.bytes)) + " · " + T.tr("%1 of it new").replace("%1", pg.size(pg.d.last.fresh_bytes)) : pg.amount < 0 ? T.tr("Counting your files") : T.tr("About %1 will be copied").replace("%1", pg.size(pg.amount))
            }
        }
        ColumnLayout {
            id: run; visible: pg.busy; Layout.fillWidth: true; spacing: 8
            readonly property var j: pg.job
            readonly property real part: j.all_bytes > 0 && j.phase !== "count" ? Math.min(1, (j.bytes ?? 0) / j.all_bytes) : 0
            Text { Layout.fillWidth: true; wrapMode: Text.Wrap; color: Theme.ink; font.pixelSize: 14; textFormat: Text.PlainText
                text: ({ count: T.tr("Counting your files"), copy: T.tr("Copying your files"), check: T.tr("Checking the copy"), tidy: T.tr("Removing old backups"), restore: T.tr("Bringing your files back") })[run.j.phase] ?? T.tr("Getting ready") }
            Rectangle {
                Layout.fillWidth: true; implicitHeight: 8; radius: 4; color: Qt.alpha(Theme.ink, .1); Accessible.role: Accessible.ProgressBar; Accessible.name: Math.round(run.part * 100) + " %"
                Rectangle { height: 8; radius: 4; width: run.part > 0 ? Math.max(8, parent.width * run.part) : 0; color: Theme.fill; Behavior on width { NumberAnimation { duration: 400; easing.type: Easing.OutCubic } } }
            }
            Text { Layout.fillWidth: true; elide: Text.ElideMiddle; color: Theme.dim; font.pixelSize: 12; textFormat: Text.PlainText
                text: run.j.phase === "count" ? T.tr("%1 files, %2").replace("%1", Number(run.j.files ?? 0).toLocaleString(Qt.locale(), "f", 0)).replace("%2", pg.size(run.j.bytes ?? 0)) : run.j.all_bytes ? T.tr("%1 of %2").replace("%1", pg.size(run.j.bytes ?? 0)).replace("%2", pg.size(run.j.all_bytes)) + (run.j.now && run.j.phase !== "check" ? " · " + run.j.now : "") : "" }
            Text { Layout.fillWidth: true; wrapMode: Text.Wrap; color: Theme.dim; font.pixelSize: 12; text: T.tr("You can close this window and go on working. Leave the disk connected.") }
        }
        SetNote { visible: text !== "" && !pg.busy; bad: !["stopped", "broken"].includes(pg.d.error); text: pg.job.error === "broken" && pg.job.what === "make" ? pg.words.broken : pg.say(pg.d.error) }
        SetSure { visible: !pg.busy && ["new", "other"].includes(pg.d.error); word: T.tr("Begin a new backup here"); onDone: pg.act("start", "new") }
        // what a complete backup could not take
        SetLine {
            visible: !pg.busy && !!pg.d.last && pg.d.missed.length > 0
            text: T.tr("Some things are not in the last backup"); sub: T.tr("They could not be read, are on another disk or are too large for this one.")
            SetPill { text: pg.pieces ? T.tr("Close") : T.tr("Show them"); on: pg.pieces; onHit: pg.pieces = !pg.pieces }
        }
        Repeater { model: pg.pieces && !pg.busy ? pg.d.missed.slice(0, 40) : []; Text { required property var modelData; Layout.fillWidth: true; elide: Text.ElideMiddle; color: Theme.dim; font.pixelSize: 12; textFormat: Text.PlainText; text: modelData[0] + " · " + ({ disk: T.tr("on another disk"), big: T.tr("too large"), broken: T.tr("damaged") }[modelData[1]] ?? T.tr("could not be read")) } }
        SetNote { visible: text !== "" && !pg.busy; bad: false; text: pg.d.last?.changed ? T.tr("Files that changed while they were copied: %1. Close your programs before the next backup to have them right.").replace("%1", pg.d.last.changed) : "" }
        SetNote { visible: text !== "" && !pg.busy; bad: false; text: !pg.job.done ? "" : pg.job.what === "check" ? T.tr("Every file in the backup was read again and is in order.") : pg.job.what === "forget" ? T.tr("The old backup was deleted.") : pg.job.what === "bring" ? T.tr("Your files are back:") + " " + pg.job.places.slice(0, 5).map(p => p[1]).join(", ") : "" }
        SetNote { visible: text !== "" && !pg.busy; text: pg.job.what !== "bring" || !pg.job.left_count ? "" : (pg.job.beside ? T.tr("The backup does not hold everything from there, so it was put beside what you have now.") + " " : "") + T.tr("Not in the backup: %1").replace("%1", pg.job.left_count) + " (" + pg.job.left.slice(0, 5).map(l => l[0]).join(", ") + (pg.job.left_count > 5 ? ", …" : "") + ")" }
        SetNote { visible: text !== "" && !pg.busy; text: pg.job.what === "make" || pg.job.done || !pg.job.ended ? "" : pg.job.error ? pg.say(pg.job.error) : pg.job.bad_count ? (pg.job.what === "check" ? T.tr("These files in the backup are damaged. The next backup copies them again:") : T.tr("These could not be brought back:")) + " " + pg.job.bad.slice(0, 5).map(b => b[0]).join(", ") : "" }
    }

    // ---- where
    SetCard {
        icon: "drive-harddisk-usb"; title: T.tr("Where the backup goes"); visible: pg.known
        corner: [SetPill { visible: !!pg.d.place; usable: !pg.busy; text: pg.choosing ? T.tr("Close") : T.tr("Change"); on: pg.choosing; onHit: pg.choosing = !pg.choosing }]
        RowLayout {
            visible: !!pg.d.place && !pg.choosing; spacing: 12
            SetFace { icon: pg.d.place?.path ? "folder" : "drive-harddisk-usb"; lively: pg.there }
            SetLine {
                text: pg.d.place?.name || T.tr("Disk without a name")
                sub: !pg.there ? pg.d.place?.why === "locked" ? pg.words.locked : pg.d.place?.near ? T.tr("Connected, but not open yet") : T.tr("Not connected") : T.tr("%1 free of %2").replace("%1", pg.size(pg.d.place.free)).replace("%2", pg.size(pg.d.place.whole))
                SetPill { visible: pg.there && !!pg.d.place?.usb; usable: !pg.busy && !pg.help.working; text: T.tr("Remove safely"); onHit: { pg.inside = null; pg.act("eject", pg.d.place.uuid) } }
                SetPill { visible: !pg.there && !!pg.d.place?.near && pg.d.place?.why !== "locked"; usable: !pg.help.working; text: T.tr("Look inside"); onHit: pg.act("mount", pg.d.place.uuid) }
            }
        }
        SetNote { visible: pg.there && !pg.choosing && pg.d.place.same === "yes"; text: T.tr("This folder is on the same disk as your files. It helps when you delete something by mistake, but if the disk breaks, the backup is lost too.") }
        SetNote { visible: pg.there && !pg.choosing && pg.d.place.same === "unknown" && !pg.d.place.usb; bad: false; text: T.tr("Avela cannot tell whether this is another disk than the one with your files.") }
        SetNote { visible: pg.there && !pg.choosing && pg.d.place.fits === "simple"; bad: false; text: T.tr("Disks of this kind cannot share unchanged files between backups, so every backup needs the whole room. Some names are written differently there; they are right again when you bring the files back.") }
        SetNote { visible: pg.there && !pg.choosing; bad: false; text: pg.d.place?.secret ? T.tr("The disk is encrypted. Without its password nobody can read the backup.") : T.tr("The backup is not encrypted: whoever has the disk can read your files. Keep it in a safe place.") }
        Repeater {
            model: ScriptModel { values: pg.choosing || !pg.d.place ? pg.d.disks.map(x => x.uuid) : [] }
            RowLayout {
                id: disk; required property string modelData
                property var k: ({ label: "", size: 0, free: -1, usb: true })
                readonly property var fresh: pg.d.disks.find(x => x.uuid === modelData)
                onFreshChanged: if (fresh) k = fresh
                Layout.fillWidth: true; spacing: 12
                SetFace { icon: disk.k.usb ? "drive-harddisk-usb" : "drive-harddisk" }
                SetLine {
                    text: disk.k.label || T.tr("Disk without a name")
                    sub: disk.k.locked ? pg.words.locked : disk.k.readonly || disk.k.fits === "readonly" ? pg.words.readonly : disk.k.free >= 0 ? T.tr("%1 free of %2").replace("%1", pg.size(disk.k.free)).replace("%2", pg.size(disk.k.whole)) : pg.size(disk.k.size)
                    SetPill { text: T.tr("Use this disk"); Accessible.name: T.tr("Use this disk") + ": " + disk.k.label; usable: !disk.k.locked && !disk.k.readonly && disk.k.fits !== "readonly" && !pg.help.working; onHit: pg.act("place", "disk", disk.modelData) }
                }
            }
        }
        SetLine {
            visible: pg.choosing || !pg.d.place
            text: pg.d.disks.length ? T.tr("Another place") : T.tr("Connect a disk now"); sub: pg.d.disks.length ? T.tr("A folder on another disk or in your network") : T.tr("It appears here by itself. Nothing on it is changed or deleted.")
            SetPill { text: T.tr("Choose a folder"); usable: !pg.help.working; onHit: where.open() }
        }
    }

    // ---- what
    SetCard {
        icon: "folder"; title: T.tr("What stays out"); visible: pg.known
        sub: pg.amount < 0 ? T.tr("Your whole personal folder goes into the backup, except for these") : T.tr("Everything else in your personal folder goes in: about %1").replace("%1", pg.size(pg.amount))
        corner: SetPill { text: T.tr("Add a folder"); onHit: skip.open() }
        Repeater {
            model: pg.parts
            SetLine {
                id: part; required property var modelData
                readonly property bool out: pg.d.out.includes(modelData[0])
                text: modelData[1]; sub: (pg.sizes ? pg.size(pg.sizes.parts[modelData[0]] ?? 0) + " · " : "") + modelData[2]
                SetSwitch { name: T.tr("Stays out") + ": " + part.modelData[1]; on: part.out; onHit: { const l = part.out ? pg.d.out.filter(x => x !== part.modelData[0]) : [...pg.d.out, part.modelData[0]]; pg.option("out", l, JSON.stringify(l)) } }
            }
        }
        Repeater {
            model: pg.d.out.filter(x => x.startsWith("/"))
            SetLine {
                id: own; required property string modelData
                text: modelData.slice(1); sub: pg.sizes?.own[modelData] !== undefined ? pg.size(pg.sizes.own[modelData]) : ""
                SetPill { text: T.tr("Take it in again"); Accessible.name: T.tr("Take it in again") + ": " + own.text; onHit: { const l = pg.d.out.filter(x => x !== own.modelData); pg.option("out", l, JSON.stringify(l)) } }
            }
        }
    }

    // ---- bringing back
    SetCard {
        icon: "folder-recent"; title: T.tr("Older backups"); visible: pg.there && !!pg.sets && !pg.inside
        sub: T.tr("Look inside to bring files back")
        Text { visible: !pg.sets?.some(s => s.backups.length); text: T.tr("Your backups appear here, one for every time."); color: Theme.dim; font.pixelSize: 13; Layout.fillWidth: true; wrapMode: Text.Wrap }
        Repeater {
            model: pg.sets ?? []
            ColumnLayout {
                id: set; required property var modelData
                visible: modelData.backups.length > 0; Layout.fillWidth: true; spacing: 12
                Text { visible: !set.modelData.mine; Layout.fillWidth: true; elide: Text.ElideRight; text: T.tr("From another computer") + ": " + set.modelData.computer + ", " + set.modelData.user; textFormat: Text.PlainText; color: Theme.dim; font.pixelSize: 12; font.weight: Font.DemiBold }
                Repeater {
                    model: pg.every ? set.modelData.backups : set.modelData.backups.slice(0, 6)
                    SetLine {
                        id: one; required property var modelData; required property int index
                        text: pg.day(modelData.when); sub: [T.tr("%1 files, %2").replace("%1", Number(modelData.files).toLocaleString(Qt.locale(), "f", 0)).replace("%2", pg.size(modelData.bytes)), modelData.bad ? T.tr("damaged files: %1").replace("%1", modelData.bad) : modelData.checked ? T.tr("checked") : ""].filter(x => x).join(" · ")
                        SetPill { text: T.tr("Look inside"); Accessible.name: text + ": " + one.text; onHit: pg.enter(set.modelData.set, one.modelData.name, one.modelData.when, "") }
                        SetPill { text: T.tr("Check"); Accessible.name: text + ": " + one.text; usable: !pg.busy && !pg.help.working && set.modelData.mine; onHit: pg.act("check", set.modelData.set, one.modelData.name) }
                        SetSure { visible: set.modelData.mine && set.modelData.backups.length > 1; opacity: one.index === 0 ? 0 : usable ? 1 : .4; word: T.tr("Delete"); usable: one.index > 0 && !pg.busy && !pg.help.working; onDone: pg.act("forget", set.modelData.set, one.modelData.name) }
                    }
                }
            }
        }
        SetPill { visible: !!pg.sets?.some(s => s.backups.length > 6); text: pg.every ? T.tr("Show fewer") : T.tr("Show all"); onHit: pg.every = !pg.every }
        SetLine { visible: !!pg.sets?.some(s => s.mine && s.backups.length); text: T.tr("Older versions of a file"); sub: T.tr("Choose a file and see how it was before"); SetPill { text: T.tr("Choose a file"); usable: !pg.help.working; onHit: which.open() } }
        SetLine { visible: !!pg.older; text: pg.older?.path ?? ""; sub: pg.older?.versions.length ? "" : T.tr("This file is in none of the backups."); SetPill { text: T.tr("Close"); onHit: pg.older = null } }
        Repeater {
            model: pg.older?.versions ?? []
            SetLine {
                id: ver; required property var modelData
                Layout.leftMargin: 18; text: T.tr("As it was: %1").replace("%1", pg.day(modelData.changed)); sub: pg.size(modelData.size)
                SetPill { text: T.tr("Bring back beside it"); Accessible.name: text + ": " + ver.text; usable: !pg.busy && !pg.help.working; onHit: pg.bring("beside", ver.modelData.set, ver.modelData.name, [pg.older.path]) }
            }
        }
    }
    SetCard {
        id: open; readonly property var chosen: Object.keys(pg.picked)
        icon: "folder-recent"; title: pg.inside ? pg.day(pg.inside.when) : ""; sub: pg.inside?.folder || T.tr("Personal folder"); visible: !!pg.inside
        corner: [SetPill { visible: !!pg.inside?.folder; text: T.tr("One level up"); onHit: pg.enter(pg.inside.set, pg.inside.name, pg.inside.when, pg.inside.folder.split("/").slice(0, -1).join("/")) }, SetPill { text: T.tr("Close"); onHit: pg.inside = null }]
        RowLayout {
            spacing: 8; visible: open.chosen.length > 0
            SetLine {
                text: T.tr("Chosen: %1").replace("%1", open.chosen.length); sub: T.tr("Beside: under a new name next to what is there now. In place: what is there now gets another name and stays. What the backup does not hold completely always goes beside.")
                SetPill { text: T.tr("Bring back beside"); on: true; usable: !pg.busy && !pg.help.working; onHit: { pg.bring("beside", pg.inside.set, pg.inside.name, open.chosen); pg.picked = {} } }
                SetSure { word: T.tr("Bring back in place"); usable: !pg.busy && !pg.help.working; onDone: { pg.bring("replace", pg.inside.set, pg.inside.name, open.chosen); pg.picked = {} } }
            }
        }
        SetField { id: find; Layout.fillWidth: true; icon: "search-symbolic"; hint: T.tr("Search in this folder"); visible: (pg.inside?.files?.length ?? 0) > 12 || text !== "" }
        Text { visible: text !== ""; Layout.fillWidth: true; color: Theme.dim; font.pixelSize: 13; text: !pg.inside?.files ? T.tr("One moment") : !pg.inside.files.length ? T.tr("This folder is empty") : "" }
        Repeater {
            id: rows
            readonly property var all: (pg.inside?.files ?? []).filter(f => !find.text || f.name.toLowerCase().includes(find.text.toLowerCase()))
            model: all.slice(0, 100)
            RowLayout {
                id: file; required property var modelData
                readonly property bool folder: modelData.kind === "d"
                Layout.fillWidth: true; spacing: 12
                SetRow {
                    icon: file.folder ? "folder" : file.modelData.kind === "l" ? "emblem-symbolic-link" : "text-x-generic"; text: file.modelData.name; note: file.folder ? "" : file.modelData.kind === "f" ? pg.size(file.modelData.size) : ""; link: file.folder; on: !file.folder && !!pg.picked[file.modelData.path]
                    onHit: if (file.folder) pg.enter(pg.inside.set, pg.inside.name, pg.inside.when, file.modelData.path); else tick.hit()
                }
                SetSwitch { id: tick; name: T.tr("Bring back") + ": " + file.modelData.name; on: !!pg.picked[file.modelData.path]; onHit: { const p = Object.assign({}, pg.picked); if (p[file.modelData.path]) delete p[file.modelData.path]; else p[file.modelData.path] = true; pg.picked = p } }
            }
        }
        Text { visible: rows.all.length > 100 || (pg.inside?.more ?? 0) > 0; Layout.fillWidth: true; wrapMode: Text.Wrap; color: Theme.dim; font.pixelSize: 12; text: T.tr("%1 more").replace("%1", rows.all.length - Math.min(100, rows.all.length) + (pg.inside?.more ?? 0)) }
    }

    // ---- by itself
    SetCard {
        icon: "preferences-system-time"; title: T.tr("By itself"); visible: !!pg.d.place
        SetLine { text: T.tr("Remind me"); sub: T.tr("When the last backup is older than this"); SetChoice { model: [["never", T.tr("Never")], ["week", T.tr("A week")], ["month", T.tr("A month")]]; value: pg.d.remind; onPick: v => pg.option("remind", v, v) } }
        SetLine { text: T.tr("Start when the disk is plugged in"); sub: pg.d.place?.path ? T.tr("Only for a disk of its own, not for a folder") : T.tr("At most once a day"); SetSwitch { name: T.tr("Start when the disk is plugged in"); usable: !pg.d.place?.path; on: pg.d.auto; onHit: pg.option("auto", !pg.d.auto, pg.d.auto ? "off" : "on") } }
        SetLine { text: T.tr("Remove old backups"); sub: T.tr("After a new complete one. All of the last week stay, then one a week for two months, then one a month. The last three always stay."); SetSwitch { name: T.tr("Remove old backups"); on: pg.d.old === "thin"; onHit: pg.option("old", on ? "keep" : "thin", on ? "keep" : "thin") } }
        SetLine { text: T.tr("Read everything again afterwards"); sub: T.tr("Count and sizes are always checked. This also finds a disk that writes wrong, but it takes much longer."); SetSwitch { name: T.tr("Read everything again afterwards"); on: pg.d.full; onHit: pg.option("full", !pg.d.full, pg.d.full ? "off" : "on") } }
    }
}
