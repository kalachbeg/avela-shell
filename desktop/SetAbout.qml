import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "I18n.js" as T

// How the computer is doing, and what is in it.
SetPage {
    id: pg
    readonly property string repo: "https://github.com/kalachbeg/avela-shell"
    property var list: []
    signal follow(string page, string text)      // leads to another page
    property var info: ({})
    property string mood: "calm"
    property var loads: []
    readonly property var here: T.here()
    readonly property var icons: ({ Computer: "computer", System: "applications-system", Processor: "cpu", Graphics: "video-card", Memory: "memory", Disk: "drive-harddisk", Kernel: "utilities-terminal", KWin: "preferences-system-windows", Uptime: "clock" })
    readonly property var facts: list.map(f => f[0] === "Uptime" ? [f[0], f[1].replace("h", T.tr("h")).replace("min", T.tr("min"))] : f)
    readonly property string system: list.find(f => f[0] === "System")?.[1] ?? ""
    function size(b) { return here.formattedDataSize(b, b < 1024 ** 3 * 100 && b >= 1024 ** 3 ? 1 : 0, Locale.DataSizeTraditionalFormat) }
    function take(line) {
        let d; try { d = JSON.parse(line) } catch (e) { return }
        if (d.user !== undefined || d.ended) return
        info = d; if (d.cpu !== null) loads = [...loads.slice(-3), d.cpu]
        mood = (d.temp ?? 0) >= 88 ? "hot" : loads.length > 1 && loads.reduce((a, b) => a + b, 0) / loads.length >= 60 ? "busy" : "calm"
    }
    Process { running: true; command: ["python3", "-I", SetKde.helper, "info"]; stdout: StdioCollector { onStreamFinished: { try { pg.list = JSON.parse(text).filter(x => x[1]) } catch (e) { console.warn("info:", e) } } } }
    Process { running: true; stdinEnabled: true; command: ["python3", "-IS", Prefs.folder + "/session/system-info.py"]; stdout: SplitParser { onRead: line => pg.take(line) } }

    Rectangle {
        Layout.fillWidth: true; implicitHeight: 148; radius: 18; border { width: 1; color: Qt.alpha(Theme.accent, .5) }
        gradient: Gradient { orientation: Gradient.Horizontal; GradientStop { position: 0; color: Qt.alpha(Theme.accent, .46) } GradientStop { position: 1; color: Qt.alpha(Theme.ink, .05) } }
        SystemFace { id: face; x: 18; anchors.verticalCenter: parent.verticalCenter; width: 112; height: 112; mood: pg.mood; awake: true; Accessible.role: Accessible.Graphic; Accessible.name: title }
        Column {
            anchors { left: face.right; leftMargin: 20; right: parent.right; rightMargin: 20; verticalCenter: parent.verticalCenter } spacing: 2
            Text { width: parent.width; text: SetWho.host; color: Theme.dim; font.pixelSize: 13; elide: Text.ElideRight; textFormat: Text.PlainText }
            Text { width: parent.width; text: T.tr(pg.mood === "hot" ? "It is getting hot" : pg.mood === "busy" ? "Working hard" : "All is calm"); color: Theme.ink; font.pixelSize: 24; font.weight: Font.DemiBold; elide: Text.ElideRight }
            Text { width: parent.width; text: "Avela" + (pg.system ? "  ·  " + pg.system : ""); color: Theme.accent; font.pixelSize: 13; elide: Text.ElideRight; textFormat: Text.PlainText }
        }
    }
    SetCard { icon: "utilities-system-monitor"; title: T.tr("In use")
        corner: SetPill { readonly property var app: { DesktopEntries.applications.values; return DesktopEntries.byId("org.kde.plasma-systemmonitor") } visible: app !== null; text: T.tr("Running programs"); onHit: Start.app(app) }
        GridLayout {
            Layout.fillWidth: true; columns: pg.wide < 560 ? 1 : pg.info.disks?.length === 1 ? 3 : 2; columnSpacing: 24; rowSpacing: 16; uniformCellWidths: true
            SystemMeter { Layout.fillWidth: true; title: T.tr("Processor"); value: (pg.info.cpu ?? 0) / 100; text: Math.round(pg.info.cpu ?? 0) + "%" }
            SystemMeter { readonly property var m: pg.info.memory ?? ({ used: 0, total: 0 }); Layout.fillWidth: true; title: T.tr("Memory"); value: m.used / (m.total || 1); text: m.total ? `${pg.size(m.used)} ${T.tr("of")} ${pg.size(m.total)}` : "" }
            Repeater {
                model: pg.info.disks?.length ?? 0
                SystemMeter { required property int index; readonly property var me: pg.info.disks?.[index] ?? ({ place: "", used: 0, total: 1 })
                    Layout.fillWidth: true; title: T.tr("Disk") + "  ·  " + (me.place === "/" ? T.tr("System") : me.place === "/home" ? T.tr("Home") : me.place.split("/").pop()); value: me.used / me.total; text: `${pg.size(me.used)} ${T.tr("of")} ${pg.size(me.total)}` }
            }
        }
        SetLine { text: T.tr("Room on the disk"); sub: T.tr("What takes it, and what can be cleared away"); SetPill { text: T.tr("Have a look"); onHit: pg.follow("doctor", T.tr("The disk is full")) } }
    }
    SetCard { icon: "computer"; title: T.tr("Details"); sub: T.tr("Useful when you ask someone for help")
        corner: SetPill { id: copy; property bool did: false; text: did ? T.tr("Copied") : T.tr("Copy"); on: did; usable: pg.list.length > 0
            onHit: { Quickshell.clipboardText = pg.facts.map(f => T.tr(f[0]) + ": " + f[1]).join("\n"); did = true; back.restart() }
            Timer { id: back; interval: 1800; onTriggered: copy.did = false } }
        GridLayout {
            Layout.fillWidth: true; columns: pg.wide < 560 ? 1 : 2; columnSpacing: 10; rowSpacing: 10; uniformCellWidths: true
            Repeater {
                model: pg.facts
                Rectangle {
                    id: fact; required property var modelData; required property int index
                    Layout.fillWidth: true; Layout.columnSpan: index === pg.facts.length - 1 && index % 2 === 0 ? parent.columns : 1; implicitHeight: 56; radius: 14; color: Qt.alpha(Theme.ink, .04); Accessible.role: Accessible.StaticText; Accessible.name: T.tr(modelData[0]) + ": " + modelData[1]
                    Icon { x: 13; anchors.verticalCenter: parent.verticalCenter; implicitSize: 28; name: pg.icons[fact.modelData[0]] ?? "" }
                    Column { x: 54; width: parent.width - 66; anchors.verticalCenter: parent.verticalCenter
                        Text { width: parent.width; text: T.tr(fact.modelData[0]); color: Theme.dim; font.pixelSize: 11 }
                        Text { width: parent.width; text: fact.modelData[1]; color: Theme.ink; font.pixelSize: 13; font.weight: Font.DemiBold; elide: Text.ElideRight; textFormat: Text.PlainText } }
                }
            }
        }
    }
    SetCard { icon: "help-about"; title: "Avela"; sub: T.tr("Free software, open to everyone")
        SetLine { text: T.tr("Made by"); sub: "Kalach (aka Manjaro)" }
        SetLine { text: T.tr("Source code"); sub: pg.repo.replace("https://", "")
            SetPill { text: T.tr("Open on GitHub"); onHit: Start.go(["xdg-open", pg.repo]) } }
        SetLine { text: T.tr("Something does not work?"); sub: T.tr("Write what happened, an idea is welcome too")
            SetPill { text: T.tr("Report a fault"); onHit: pg.follow("doctor", T.tr("Report a fault")) } }
    }
    // a window of its own asks, because this one goes away with Avela
    SetCard { visible: !Quickshell.env("AVELA_WINDOW"); icon: "preferences-system-backup"; title: T.tr("Your desktop from before"); sub: T.tr("Avela copied it before the first change")
        SetLine { text: T.tr("Back to my old desktop"); sub: T.tr("Avela stays and is one click away. It tells you first what will happen")
            SetPill { text: T.tr("Go back"); onHit: Quickshell.execDetached([Prefs.folder + "/lib/old.sh", "window", "back"]) } }
        SetLine { text: T.tr("Back to my old desktop, without Avela"); sub: T.tr("Avela is taken off the computer. It asks twice")
            SetPill { text: T.tr("Remove Avela"); onHit: Quickshell.execDetached([Prefs.folder + "/lib/old.sh", "window", "away"]) } }
    }
}
