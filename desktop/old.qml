//@ pragma UseQApplication
//@ pragma IconTheme Avela
//@ pragma AppId avela-settings
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "I18n.js" as T

// The way back to the desktop from before Avela, asked for in the settings. lib/old.sh does the work beside this window; it goes on when the window is closed.
ShellRoot {
    id: root
    readonly property string dir: Quickshell.env("AVELA_DIR"); readonly property string work: dir.replace(/\/program$/, "")
    readonly property bool away: Quickshell.env("AVELA_OLD") === "away"      // Avela goes, too
    property var d: null
    property var now: ({})
    property string page: "ask"      // ask, sure, work, end, wrong
    property var ticked: []
    property bool meant: false
    readonly property string day: d?.day ? Qt.locale().toString(new Date(d.day + "T12:00"), "d MMMM yyyy") : ""
    readonly property bool other: !!d?.desktop && !/KDE/.test(d.desktop)      // it was not Plasma
    readonly property var later: (now.later ?? "").split(" ").filter(x => x)
    readonly property var steps: away ? ["copy", "password", "panels", "settings", "parts", "files"] : ["copy", "panels", "settings"]
    readonly property var words: ({ copy: "Copying what you have now", password: "Waiting for your password", panels: "Your panels", parts: "Avela's parts in the system", files: "Avela's files", settings: "Your settings", panels2: "Your panels", end: "Your panels" })
    function go() { page = "work"; now = {}; Quickshell.execDetached([dir + "/lib/old.sh", "start", away ? "away" : "back", ...(away ? ticked : [])]) }
    function leave() { win.visible = false; tidy.running = true }
    function read(t) {
        const n = {}; t.split("\n").forEach(l => { const i = l.indexOf("="); if (i > 0) n[l.slice(0, i)] = l.slice(i + 1) })
        if (page === "ask" && n.state !== "working" || !n.state) return
        now = n; page = n.state === "done" ? "end" : n.state === "working" ? "work" : "wrong"
    }
    Process { id: tidy; command: [root.dir + "/lib/old.sh", "tidy"]; onExited: Qt.quit() }
    FileView { path: root.work + "/facts"; printErrors: false; onLoaded: { try { root.d = JSON.parse(text()) } catch (e) { root.d = {} } } onLoadFailed: root.d = {} }
    FileView { id: file; path: root.work + "/now"; watchChanges: true; printErrors: false; onFileChanged: reload(); onLoaded: root.read(text()) }
    Timer { running: root.page === "work"; repeat: true; interval: 1000; onTriggered: file.reload() }      // the file is replaced every time, and the first one may come late
    Component.onCompleted: Quickshell.watchFiles = false

    component Say: Text { Layout.fillWidth: true; wrapMode: Text.Wrap; textFormat: Text.PlainText; color: Theme.dim; font.pixelSize: 13; lineHeight: 1.15; visible: text !== ""; Accessible.role: Accessible.StaticText; Accessible.name: text }
    component Point: RowLayout { property alias text: said.text; property bool done: false; visible: text !== ""; spacing: 10; Rectangle { Layout.alignment: Qt.AlignTop; Layout.topMargin: 7; implicitWidth: 5; implicitHeight: 5; radius: 3; color: Theme.accent } Say { id: said; color: Theme.ink } }
    FloatingWindow {
        id: win
        visible: root.d !== null; implicitWidth: 600; implicitHeight: Math.min(680, body.implicitHeight + foot.height + 72); minimumSize: Qt.size(440, 340); title: head.text; color: Theme.surface; surfaceFormat.opaque: false
        BackgroundEffect.blurRegion: Region { width: Theme.sheer ? win.width : 0; height: win.height }
        Grain { anchors.fill: parent }
        onClosed: root.leave()
        Shortcut { sequences: ["Escape"]; onActivated: root.leave() }
        Flickable {
            id: view; anchors { left: parent.left; right: parent.right; top: parent.top; bottom: foot.top; bottomMargin: 12 } contentHeight: body.implicitHeight + 36; clip: true; boundsBehavior: Flickable.StopAtBounds
            function show(i) { if (!i) return; const y = i.mapToItem(body, 0, 0).y + 24; if (y < contentY) contentY = Math.max(0, y - 12); else if (y + i.height > contentY + height) contentY = Math.min(contentHeight - height, y + i.height + 12 - height) }
            Connections { target: win.contentItem.Window; function onActiveFocusItemChanged() { let p = win.contentItem.Window.activeFocusItem; for (let q = p; q; q = q.parent) if (q === body) { view.show(p); break } } }
            ColumnLayout {
                id: body; x: 24; y: 24; width: view.width - 48; spacing: 14
                RowLayout {
                    spacing: 14
                    SetFace { implicitWidth: 60; implicitHeight: 60; radius: 18; icon: root.away ? "edit-delete" : "edit-undo" }
                    ColumnLayout {
                        spacing: 2; Layout.fillWidth: true
                        Text { id: head; Layout.fillWidth: true; color: Theme.ink; font.pixelSize: 20; font.weight: Font.DemiBold; wrapMode: Text.Wrap; Accessible.role: Accessible.Heading; Accessible.name: text
                            text: root.page === "end" ? T.tr(root.away ? "Avela is removed" : "Your old desktop is back") : root.page === "wrong" ? T.tr("That did not work.") : T.tr(root.away ? "Back to my old desktop, without Avela" : "Back to my old desktop") }
                        Say { visible: root.page === "ask" && root.day !== ""; text: T.tr("As it was on %1").replace("%1", root.day) }
                    }
                }
                // ---- what will happen
                SetCard {
                    visible: root.page === "ask" && root.d !== null; title: T.tr("What happens")
                    Point { text: T.tr("Colours, icons, pointers, panels, wallpaper, terminal and lock screen become as they were before Avela.") }
                    Point { text: T.tr("You stay logged in, and your programs stay open.") }
                    Point { visible: root.away; text: T.tr("Avela is taken off this computer: its desktop, icons, pointers and services.") }
                    Point { visible: root.away && !!root.d?.login; text: T.tr("The login screen from before comes back at the next start.") }
                    Point { visible: root.away && (root.d?.system ?? 0) > 0; text: T.tr("You are asked for your password once.") }
                    Point { visible: root.away && (root.d?.people ?? 0) > 0; text: T.tr("The other people on this computer lose Avela, too.") }
                    Point { visible: root.other; text: T.tr("Before Avela you used %1. Choose it on the login screen; until then you see Plasma.").replace("%1", root.d?.desktop ?? "") }
                }
                SetCard {
                    visible: root.page === "ask" && root.d !== null; title: T.tr("What stays")
                    Point { visible: !root.away; text: T.tr("Avela and your settings in it. \"Avela\" in the start menu brings all of it back with one click.") }
                    Point { visible: !root.away; text: T.tr("The login screen.") }
                    Point { text: T.tr("Your own files and programs.") }
                    Point { text: T.tr("A copy of the settings you have now, in %1.").replace("%1", "~/Avela-backup") }
                }
                SetNote { visible: root.page === "ask" && root.d !== null && !root.d.first; bad: false; text: T.tr("When Avela was installed here, it did not make copies yet. What the installer wrote down comes back. The rest gets KDE's own look, Breeze.") }
                // ---- without Avela: the second step
                SetCard {
                    visible: root.page === "sure" && (root.d?.packages?.length ?? 0) > 0; title: T.tr("Programs that came with Avela"); sub: T.tr("They stay, unless you tick them")
                    Repeater {
                        model: root.d?.packages ?? []
                        SetLine { id: one; required property var modelData; text: modelData[0]; sub: [modelData[1], modelData[2]].filter(x => x).join("  ·  ")
                            SetSwitch { name: T.tr("Remove %1").replace("%1", one.modelData[0]); on: root.ticked.includes(one.modelData[0]); onHit: root.ticked = on ? root.ticked.filter(x => x !== one.modelData[0]) : [...root.ticked, one.modelData[0]] } }
                    }
                }
                Say { visible: root.page === "sure" && (root.d?.stay?.length ?? 0) > 0; text: T.tr("These came with Avela too. They stay, because Plasma or other programs need them:") + " " + (root.d?.stay ?? []).join(", ") }
                SetCard {
                    visible: root.page === "sure"
                    SetLine { text: T.tr("Yes, remove Avela from this computer"); sub: T.tr("To have it again you would install it again.")
                        SetSwitch { id: yes; name: T.tr("Yes, remove Avela from this computer"); on: root.meant; onHit: root.meant = !root.meant } }
                }
                // ---- it works
                SetCard {
                    visible: root.page === "work"
                    SetWait { readonly property int at: ["panels2", "end"].includes(root.now.step) ? root.steps.length - 1 : Math.max(0, root.steps.indexOf(root.now.step ?? "copy")); step: ["working", at + 1, root.steps.length]; word: T.tr(root.words[root.now.step ?? "copy"] ?? "Your settings") }
                    Say { visible: root.now.step !== "password"; text: T.tr("The panels are gone for a moment. You can close this window, it goes on without it.") }
                }
                // ---- how it went
                SetCard {
                    visible: root.page === "end"
                    Point { text: root.away ? "" : T.tr("\"Avela\" in the start menu brings Avela back with one click.") }
                    Point { text: T.tr("Log out and in once, so that every program sees the change.") }
                    Point { visible: root.other; text: T.tr("Before Avela you used %1. Choose it on the login screen.").replace("%1", root.d?.desktop ?? "") }
                    Point { visible: root.later.includes("file"); text: T.tr("Plasma did not start with your old panels, so it made new ones. The old ones are in the copy.") }
                    Point { visible: root.later.includes("panel"); text: T.tr("There was no panel, so you have Plasma's usual one now.") }
                    Point { visible: root.later.includes("keys"); text: T.tr("Some shortcuts could not be given back. Look in the system settings under Keyboard.") }
                    Point { readonly property string held: root.later.filter(x => x.startsWith("stays:")).map(x => x.slice(6).replace(/,/g, ", ")).join(", "); text: held ? T.tr("These programs stayed, because others need them:") + " " + held : "" }
                    SetLine { text: T.tr("The copies of your settings"); sub: "~/Avela-backup"
                        SetPill { text: T.tr("Open folder"); onHit: Quickshell.execDetached(["systemd-run", "--user", "--collect", "--quiet", "xdg-open", root.d?.place ?? ""]) } }
                }
                SetNote { visible: root.page === "wrong"; text: root.now.why ?? "" }
                Say { visible: root.page === "wrong" && root.now.state !== "refused"; text: T.tr("Trying again goes on where it ended. What you had is in %1.").replace("%1", "~/Avela-backup") }
            }
        }
        RowLayout {
            id: foot; anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 24; topMargin: 0 } spacing: 8
            Item { Layout.fillWidth: true }
            SetPill { id: no; focus: true; text: T.tr(root.page === "ask" || root.page === "sure" ? "Cancel" : "Close"); onHit: root.leave(); Component.onCompleted: forceActiveFocus() }
            SetPill { visible: root.page === "ask" && root.d !== null; on: true; text: T.tr(root.away ? "Continue" : "Bring it back"); onHit: if (root.away) { root.page = "sure"; no.forceActiveFocus() } else { no.forceActiveFocus(); root.go() } }
            SetPill { visible: root.page === "sure"; usable: root.meant; on: root.meant; text: T.tr("Remove Avela"); onHit: { no.forceActiveFocus(); root.go() } }
            SetPill { visible: root.page === "wrong"; on: true; text: T.tr("Try again"); onHit: { no.forceActiveFocus(); root.go() } }
        }
    }
}
