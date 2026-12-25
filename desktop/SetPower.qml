import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import "I18n.js" as T

// What happens when you are away, how fast the computer works, and what starts with it.
SetPage {
    id: pg
    readonly property var battery: UPower.displayDevice?.ready && UPower.displayDevice.isLaptopBattery ? UPower.displayDevice : null
    property bool profiles: false      // something on this computer can change the speed
    Process { running: true; command: ["busctl", "--system", "status", "net.hadess.PowerProfiles"]; onExited: code => pg.profiles = code === 0 }
    function minutes(list, now) { return [...new Set([...list, now])].sort((a, b) => (a || 1e9) - (b || 1e9)).map(m => [m, m ? m < 60 || m % 60 ? m + " " + T.tr("min") : m / 60 + " " + T.tr(m === 60 ? "hour" : "hours") : T.tr("Never")]) }
    component When: SetLine {
        id: when; property string key; property var list
        SetChoice { Layout.maximumWidth: 380; model: pg.minutes(when.list, Prefs[when.key]); value: Prefs[when.key]; onPick: v => Prefs.set(when.key, v) }
    }
    SetCard { icon: "preferences-system-power-management"; title: T.tr("Battery"); visible: pg.battery !== null
        SetLine { text: Math.round((pg.battery?.percentage ?? 0) * 100) + "%"; sub: pg.battery?.state === UPowerDeviceState.Charging ? T.tr("Charging") : pg.battery?.state === UPowerDeviceState.FullyCharged ? T.tr("Full") : "" } }
    SetCard { icon: "system-lock-screen"; title: T.tr("When you are away"); sub: T.tr("A film or a call keeps the computer awake.")
        When { key: "lockAfter"; list: [5, 10, 30, 0]; text: T.tr("Lock the screen") }
        When { key: "darkAfter"; list: [5, 15, 30, 0]; text: T.tr("Turn the screen off") }
        When { key: "sleepAfter"; list: [30, 60, 120, 0]; text: T.tr("Go to sleep") } }
    SetCard { icon: "preferences-system-performance"; title: T.tr("Speed and power use"); visible: pg.profiles
        SetLine { text: T.tr("How the computer works"); SetChoice {
            Layout.maximumWidth: 420; value: PowerProfiles.profile; onPick: v => PowerProfiles.profile = v
            model: [[PowerProfile.PowerSaver, T.tr("Quiet")], [PowerProfile.Balanced, T.tr("Balanced")], ...(PowerProfiles.hasPerformanceProfile ? [[PowerProfile.Performance, T.tr("Fast")]] : [])] } } }

    // ---- programs that start with the session
    property var starts: []
    function cmd(...a) { return ["python3", "-I", Prefs.folder + "/session/autostart.py", ...a] }
    Process { id: read; running: true; command: pg.cmd("list"); stdout: StdioCollector { onStreamFinished: { try { pg.starts = JSON.parse(text) } catch (e) {} } } }
    Process { id: write; property var next: []; onExited: if (next.length) exec(next.shift()); else read.running = true }
    function change(...a) { if (write.running) write.next.push(cmd(...a)); else write.exec(cmd(...a)) }
    function flip(e) { starts = starts.map(x => x.id === e.id ? Object.assign({}, x, { on: !e.on }) : x); change("set", e.id, String(!e.on)) }
    SetCard { icon: "system-run"; title: T.tr("Start by themselves"); sub: T.tr("Programs that open when you log in")
        corner: SetPill { text: T.tr("Add"); on: more.open; onHit: { more.open = !more.open; if (more.open) { find.text = ""; find.input.forceActiveFocus() } } }
        SetField { id: find; visible: more.open; Layout.fillWidth: true; icon: "search-symbolic"; hint: T.tr("Search"); input.Keys.onEscapePressed: more.open = false; onAccepted: if (text && more.count) more.take(more.model[0]) }
        Text { visible: more.open && more.count === 0; text: T.tr("No results"); color: Theme.dim; font.pixelSize: 13 }
        ListView {
            id: more; property bool open: false
            function take(a) { open = false; pg.change("add", a.id + ".desktop") }
            visible: open && count > 0; Layout.fillWidth: true; implicitHeight: Math.min(230, contentHeight); clip: true; spacing: 4; boundsBehavior: Flickable.StopAtBounds
            model: open ? (find.text.trim() ? Search.find(find.text) : Search.all).filter(a => !pg.starts.some(s => s.id === a.id + ".desktop")) : []
            delegate: SetRow { required property var modelData; width: ListView.view.width; link: true; icon: modelData.icon; text: modelData.name; onHit: more.take(modelData) }
        }
        Text { visible: pg.starts.length === 0 && !more.open; text: T.tr("Nothing yet"); color: Theme.dim; font.pixelSize: 13 }
        Repeater { model: pg.starts; SetLine {
            required property var modelData
            icon: modelData.icon || "application-x-executable"; text: modelData.name
            SetPill { visible: modelData.mine; text: T.tr("Remove"); onHit: { pg.starts = pg.starts.filter(x => x.id !== modelData.id); pg.change("drop", modelData.id) } }
            SetSwitch { name: modelData.name; on: modelData.on; onHit: pg.flip(modelData) } } }
    }
}
