import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import "I18n.js" as T

// Opened by the sign at the top left: how the computer is doing. Nothing is measured while it is closed.
PanelWindow {
    id: win
    readonly property bool open: Ui.popup === "system"
    visible: open || box.x > box.away
    screen: Ui.screen ?? Quickshell.screens[0]
    WlrLayershell.namespace: "utility"
    BackgroundEffect.blurRegion: Region { item: box; radius: Theme.radius }
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    mask: open ? null : nothing
    Region { id: nothing }
    onOpenChanged: if (open) { live = false; mood = "calm"; cpus = []; cards = []; downs = []; ups = []; programs.reset(); page.contentY = 0; keys.forceActiveFocus() } else rest.stop()

    property var who: ({ user: "", processor: "", cards: 0 })
    property var info: ({})
    property bool live: false      // false until the first answer after opening
    property var cpus: []       // the last minute of each
    property var cards: []
    property var downs: []
    property var ups: []
    readonly property var here: Qt.locale()
    readonly property int hour: clock.date.getHours()
    SystemClock { id: clock; precision: SystemClock.Minutes; enabled: win.open }

    // calm, busy or hot. It rises at once, but only comes down after a quiet while.
    property string mood: "calm"
    readonly property var moods: ["calm", "busy", "hot"]
    readonly property bool hotCpu: (info.temp ?? 0) >= 88
    function feel() {
        const mean = a => a.length < 2 ? 0 : a.slice(-4).reduce((x, y) => x + y, 0) / Math.min(4, a.length)
        const now = hotCpu || info.graphics.some(g => g.temp >= 86) ? 2 : Math.max(mean(cpus), ...cards.map(mean)) >= 60 ? 1 : 0
        if (now >= moods.indexOf(mood)) { mood = moods[now]; rest.stop() }
        else { rest.next = moods[now]; if (!rest.running) rest.start() }
    }
    Timer { id: rest; property string next; interval: 12000; onTriggered: win.mood = next }

    function keep(list, v) { return [...list.slice(-30), v] }
    function amount(b, from) { const p = Math.floor(Math.log2(Math.max(1, b)) / 10); return here.formattedDataSize(b, p >= from && b / Math.pow(1024, p) < 100 ? 1 : 0, Locale.DataSizeTraditionalFormat) }
    function size(b) { return amount(b, 3) }
    function speed(b) { return (b < 1024 ? amount(1024, 2).replace("1", b < 512 ? "0" : "1") : amount(b, 2)) + "/s" }
    function degrees(t) { return Math.round(t) + " °C" }
    function since(s) {
        const m = Math.floor(s / 60), h = Math.floor(m / 60), d = Math.floor(h / 24)
        return d ? `${d} ${T.tr("d")} ${h % 24} ${T.tr("h")}` : h ? `${h} ${T.tr("h")} ${m % 60} ${T.tr("min")}` : `${m} ${T.tr("min")}`
    }
    function take(line) {
        let d; try { d = JSON.parse(line) } catch (e) { return }
        if (d.user !== undefined) { who = d; return }
        if (d.ended) { programs.note(d.ended, d.how); return }
        d.programs = d.programs ?? info.programs
        info = d; live = true
        if (d.cpu !== null) cpus = keep(cpus, d.cpu)
        cards = d.graphics.map((g, i) => g.load === null ? [] : keep(cards[i] ?? [], g.load))
        if (d.net) { downs = keep(downs, d.net.down); ups = keep(ups, d.net.up) }
        feel()
    }
    Process {
        id: helper; running: win.open; stdinEnabled: true
        command: ["python3", "-IS", Prefs.folder + "/session/system-info.py"]
        stdout: SplitParser { onRead: line => { if (win.open) win.take(line) } }
    }

    // what is folded away stays so
    FileView {
        id: file; path: Quickshell.env("HOME") + "/.config/avela/system.json"; printErrors: false
        JsonAdapter { id: store; property var folded: ["ram", "disks"] }
    }
    function turn(name) { store.folded = store.folded.includes(name) ? store.folded.filter(n => n !== name) : [...store.folded, name]; file.writeAdapter() }
    function show(part, name) { if (store.folded.includes(name)) turn(name); reveal.part = part; reveal.restart() }
    Timer { id: reveal; property Item part; interval: 240; onTriggered: win.scroll(part.y) }
    // what the Tab key reaches comes into view
    readonly property Item focused: keys.Window.activeFocusItem
    onFocusedChanged: {
        let up = focused; while (up && up !== column) up = up.parent
        if (!up || page.moving) return
        const y = focused.mapToItem(column, 0, 0).y
        if (y < page.contentY || y + focused.height > page.contentY + page.height) scroll(y - 40)
    }
    function scroll(y) { glide.to = Math.max(0, Math.min(page.contentHeight - page.height, y)); glide.restart() }

    component Fact: Row {
        property string title; property string text; property bool hot: false
        spacing: 6
        Text { text: parent.title; color: Theme.dim; font.pixelSize: 12 }
        Text { text: parent.text; color: parent.hot ? "#ff8a7a" : Theme.ink; font.pixelSize: 12; font.weight: Font.DemiBold; font.features: { "tnum": 1 } }
    }

    MouseArea { anchors.fill: parent; onClicked: Ui.close() }
    Surface {
        id: box
        readonly property real away: -width - 12
        x: win.open && win.backingWindowVisible ? 8 : away; y: 52; width: 408; height: Math.min(win.info.up === undefined ? 1e5 : page.y + column.implicitHeight + 16, win.height - 60)
        Behavior on x { NumberAnimation { duration: win.open ? 320 : 200; easing.type: win.open ? Easing.OutCubic : Easing.InCubic } }
        MouseArea { anchors.fill: parent }
        Item {
            id: keys; focus: true; anchors.fill: parent
            Keys.onPressed: e => {
                const by = { [Qt.Key_Down]: 80, [Qt.Key_Up]: -80, [Qt.Key_PageDown]: page.height * .8, [Qt.Key_PageUp]: -page.height * .8, [Qt.Key_Home]: -1e5, [Qt.Key_End]: 1e5 }[e.key]
                if (e.key === Qt.Key_Escape) { if (programs.sure) programs.sure = ""; else Ui.close() }
                else if (by) win.scroll(page.contentY + by)
                else return
                e.accepted = true
            }

            // ---- greeting
            Item {
                id: hello; x: 18; y: 18; width: parent.width - 36; height: 86
                SystemMascot { id: face; mood: win.mood; awake: win.open }
                Column {
                    anchors { left: face.right; leftMargin: 16; right: parent.right; verticalCenter: parent.verticalCenter } spacing: 1
                    Text { width: parent.width; text: T.tr(win.hour >= 5 && win.hour < 11 ? "Good morning" : win.hour >= 11 && win.hour < 18 ? "Good afternoon" : "Good evening"); color: Theme.dim; font.pixelSize: 13; elide: Text.ElideRight }
                    Text { width: parent.width; text: win.who.user || Quickshell.env("USER"); color: Theme.ink; font.pixelSize: 21; font.weight: Font.DemiBold; elide: Text.ElideRight; textFormat: Text.PlainText }
                    Text { width: parent.width; topPadding: 4; elide: Text.ElideRight; font.pixelSize: 12; color: win.mood === "hot" ? "#ff8a7a" : Theme.accent; text: T.tr(win.mood === "hot" ? "It is getting hot" : win.mood === "busy" ? "Working hard" : "All is calm") }
                }
                Column {
                    anchors { right: parent.right; rightMargin: 4; bottom: parent.bottom; bottomMargin: 9 } visible: win.info.up !== undefined
                    Text { anchors.right: parent.right; text: T.tr("Uptime"); color: Theme.dim; font.pixelSize: 11 }
                    Text { anchors.right: parent.right; text: win.since(win.info.up ?? 0); color: Theme.ink; font.pixelSize: 12; font.weight: Font.DemiBold; font.features: { "tnum": 1 } }
                }
            }

            // ---- at a glance
            RowLayout {
                id: rings; anchors { left: parent.left; right: parent.right; top: hello.bottom; margins: 16; topMargin: 16 } spacing: 8; uniformCellSizes: true
                SystemRing { Layout.fillWidth: true; title: T.tr("Processor"); value: win.live ? win.info.cpu ?? -1 : -1; sub: win.info.temp ? win.degrees(win.info.temp) : win.info.ghz ? win.here.toString(win.info.ghz, "f", 1) + " GHz" : ""; hot: win.hotCpu; onClicked: win.show(cpu, "cpu") }
                SystemRing {      // of two cards the busier one
                    readonly property var card: (win.info.graphics ?? []).reduce((a, b) => (b.load ?? -1) > (a?.load ?? -1) ? b : a, null)
                    visible: win.info.graphics ? (card?.load ?? null) !== null : win.who.cards > 0; Layout.fillWidth: true; title: T.tr("Graphics"); value: win.live ? card?.load ?? -1 : -1; sub: card?.temp ? win.degrees(card.temp) : ""; hot: (card?.temp ?? 0) >= 86; onClicked: win.show(gpu, "gpu")
                }
                SystemRing { readonly property var m: win.info.memory; Layout.fillWidth: true; title: T.tr("Memory"); value: win.live && m ? 100 * m.used / m.total : -1; sub: m ? win.size(m.used) : ""; onClicked: win.show(ram, "ram") }
            }

            // ---- the parts
            Flickable {
                id: page; anchors { left: parent.left; right: parent.right; top: rings.bottom; bottom: parent.bottom; topMargin: 8; bottomMargin: 1 }
                contentHeight: column.implicitHeight + 16; clip: true; boundsBehavior: Flickable.StopAtBounds
                NumberAnimation { id: glide; target: page; property: "contentY"; duration: 260; easing.type: Easing.OutCubic }
                Column {
                    id: column; x: 16; width: page.width - 32; spacing: 8
                    SystemPart {
                        id: cpu; width: parent.width; icon: "cpu"; title: T.tr("Processor"); sub: win.who.processor; value: win.live ? Math.round(win.info.cpu ?? 0) + "%" : ""; folded: store.folded.includes("cpu"); onTurned: win.turn("cpu")
                        SystemGraph { width: parent.width; values: win.cpus }
                        Row {
                            id: cores; readonly property int many: win.info.cores?.length ?? 0
                            width: parent.width; height: 26; spacing: many > 40 ? 1 : many > 20 ? 3 : 5
                            Accessible.role: Accessible.StaticText; Accessible.name: many + " " + T.tr("cores")
                            Repeater {
                                model: cores.many
                                Rectangle {
                                    id: core; required property int index
                                    readonly property real load: (win.info.cores?.[index] ?? 0) / 100
                                    width: (cores.width - (cores.many - 1) * cores.spacing) / cores.many; height: 26; radius: Math.min(4, width / 2); color: Qt.alpha(Theme.ink, .08)
                                    Rectangle { anchors.bottom: parent.bottom; width: parent.width; radius: parent.radius; height: 26 * core.load; color: Theme.fill; Behavior on height { NumberAnimation { duration: 450; easing.type: Easing.OutCubic } } }
                                }
                            }
                        }
                        Item {
                            width: parent.width; height: 16; visible: !!win.info.ghz || !!win.info.temp
                            Fact { visible: !!win.info.ghz; title: T.tr("Speed"); text: win.here.toString(win.info.ghz ?? 0, "f", 1) + " GHz" }
                            Fact { anchors.right: parent.right; visible: !!win.info.temp; title: T.tr("Temperature"); text: win.degrees(win.info.temp ?? 0); hot: win.hotCpu }
                        }
                    }
                    Column {
                        id: gpu; width: parent.width; spacing: 8; visible: cardlist.count > 0
                        Repeater {
                            id: cardlist; model: win.info.graphics?.length ?? 0
                            SystemPart {
                                id: card; required property int index
                                readonly property var me: win.info.graphics?.[index] ?? ({})
                                width: gpu.width; icon: "video-card"; title: T.tr("Graphics"); sub: me.name ?? ""; value: me.asleep ? T.tr("Resting") : (me.load ?? null) !== null ? Math.round(me.load) + "%" : ""; folded: store.folded.includes("gpu"); onTurned: win.turn("gpu")
                                SystemGraph { width: parent.width; visible: (win.cards[card.index]?.length ?? 0) > 0; values: win.cards[card.index] ?? [] }
                                SystemMeter { width: parent.width; visible: !!card.me.total; title: T.tr("Memory"); value: (card.me.used ?? 0) / (card.me.total || 1); text: `${win.size(card.me.used ?? 0)} ${T.tr("of")} ${win.size(card.me.total ?? 0)}` }
                                Item {
                                    width: parent.width; height: 16; visible: !!card.me.watt || !!card.me.temp
                                    Fact { visible: !!card.me.watt; title: T.tr("Power"); text: Math.round(card.me.watt ?? 0) + " W" }
                                    Fact { anchors.right: parent.right; visible: !!card.me.temp; title: T.tr("Temperature"); text: win.degrees(card.me.temp ?? 0); hot: card.me.temp >= 86 }
                                }
                                Text { visible: !!card.me.asleep; text: T.tr("It rests to save power"); color: Theme.dim; font.pixelSize: 12 }
                            }
                        }
                    }
                    SystemPart {
                        id: ram; readonly property var m: win.info.memory ?? ({ total: 1, used: 0, swap: 0, swapped: 0 })
                        width: parent.width; visible: !!win.info.memory; icon: "memory"; title: T.tr("Memory"); value: `${win.size(m.used)} ${T.tr("of")} ${win.size(m.total)}`; folded: store.folded.includes("ram"); onTurned: win.turn("ram")
                        SystemMeter { width: parent.width; title: T.tr("In use"); value: ram.m.used / ram.m.total; text: Math.round(100 * value) + "%" }
                        SystemMeter { width: parent.width; visible: ram.m.swap > 0; title: T.tr("Swap"); value: ram.m.swapped / (ram.m.swap || 1); text: `${win.size(ram.m.swapped)} ${T.tr("of")} ${win.size(ram.m.swap)}` }
                    }
                    SystemPart {
                        width: parent.width; visible: (win.info.programs?.list.length ?? 0) > 0; icon: "utilities-system-monitor"; title: T.tr("Programs"); folded: store.folded.includes("programs"); onTurned: win.turn("programs")
                        SystemPrograms { id: programs; width: parent.width; list: win.info.programs?.list ?? []; onEnd: id => helper.write("end " + id + "\n") }
                    }
                    SystemPart {
                        id: net; readonly property real peak: Math.max(32 * 1024, ...win.downs, ...win.ups) * 1.1
                        width: parent.width; visible: !!win.info.net; icon: "network-wired"; title: T.tr("Network"); value: folded ? win.speed(win.info.net?.down ?? 0) : ""; folded: store.folded.includes("net"); onTurned: win.turn("net")
                        SystemGraph { width: parent.width; values: win.downs; second: win.ups; most: net.peak }
                        Item {
                            width: parent.width; height: 16
                            Row { spacing: 7; Rectangle { anchors.verticalCenter: parent.verticalCenter; width: 10; height: 4; radius: 2; color: Theme.accent } Fact { title: T.tr("Down"); text: win.speed(win.info.net?.down ?? 0) } }
                            Row { anchors.right: parent.right; spacing: 7; Rectangle { anchors.verticalCenter: parent.verticalCenter; width: 10; height: 4; radius: 2; color: Qt.alpha(Theme.ink, .62) } Fact { title: T.tr("Up"); text: win.speed(win.info.net?.up ?? 0) } }
                        }
                    }
                    SystemPart {
                        id: drives; readonly property var all: win.info.disks ?? []
                        width: parent.width; visible: all.length > 0; icon: "drive-harddisk"; title: T.tr("Disks"); value: folded && all.length ? `${win.size(all[0].total - all[0].used)} ${T.tr("free")}` : ""; folded: store.folded.includes("disks"); onTurned: win.turn("disks")
                        Repeater {
                            model: drives.all.length
                            Column {
                                id: disk; required property int index
                                readonly property var me: drives.all[index] ?? ({ place: "", used: 0, total: 1, read: null, write: null })
                                width: parent.width; spacing: 7
                                SystemMeter { width: parent.width; title: disk.me.place === "/" ? T.tr("System") : disk.me.place === "/home" ? T.tr("Home") : disk.me.place.split("/").pop(); value: disk.me.used / disk.me.total; text: `${win.size(disk.me.used)} ${T.tr("of")} ${win.size(disk.me.total)}` }
                                Item {
                                    width: parent.width; height: 16; visible: disk.me.read !== null
                                    Fact { title: T.tr("Read"); text: win.speed(disk.me.read ?? 0) }
                                    Fact { anchors.right: parent.right; title: T.tr("Write"); text: win.speed(disk.me.write ?? 0) }
                                }
                            }
                        }
                    }
                }
            }
            Rectangle { x: 16; y: page.y; width: page.width - 32; height: 1; color: Theme.line; opacity: Math.min(1, page.contentY / 12) }
            Rectangle { visible: page.contentHeight > page.height + 1; x: parent.width - 8; width: 3; radius: 1.5; color: Theme.ink; opacity: page.moving || glide.running ? .4 : .16; y: page.y + (page.height - height) * page.contentY / Math.max(1, page.contentHeight - page.height); height: Math.max(30, page.height * page.height / page.contentHeight); Behavior on opacity { NumberAnimation { duration: 200 } } }
        }
    }
}
