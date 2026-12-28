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

    // ---- KDE locks, darkens and sleeps; this shows and changes its settings, see session/power.py
    property var st: null
    function power(...a) { return ["python3", "-I", Prefs.folder + "/session/power.py", ...a] }
    function look(profile) { ask.exec(power("state", ...(profile ? [profile] : []))) }
    Component.onCompleted: look()
    Process { id: ask; stdout: StdioCollector { onStreamFinished: { try { const s = JSON.parse(text); if (!tell.running) pg.st = s } catch (e) {} } } }
    Process { id: tell; property var next: []; onExited: if (next.length) exec(next.shift()); else pg.look(pg.st.profile) }
    function set(key, v) { st = Object.assign({}, st, { [key]: v }); const c = power("set", st.profile, key, String(v)); if (tell.running) tell.next.push(c); else tell.exec(c) }
    function time(s) { return s < 0 ? T.tr("As above") : s % 60 ? s + " " + T.tr("sec") : s % 3600 ? s / 60 + " " + T.tr("min") : s / 3600 + " " + T.tr(s === 3600 ? "hour" : "hours") }
    component When: SetLine {
        id: when; property string key; property var list
        property string none: T.tr("Never")
        readonly property int now: pg.st?.[key] ?? 0
        function rank(s) { return s < 0 ? 2e9 : s || (key === "darklocked" ? 0 : 1e9) }
        SetChoice { Layout.maximumWidth: Math.max(200, Math.min(430, pg.wide - 230)); model: [...new Set([...when.list, when.now])].sort((a, b) => rank(a) - rank(b)).map(s => [s, s ? pg.time(s) : when.none]); value: when.now; onPick: v => pg.set(when.key, v) }
    }
    SetCard { icon: "preferences-system-power-management"; title: T.tr("Battery"); visible: pg.battery !== null
        SetLine { text: Math.round((pg.battery?.percentage ?? 0) * 100) + "%"; sub: pg.battery?.state === UPowerDeviceState.Charging ? T.tr("Charging") : pg.battery?.state === UPowerDeviceState.FullyCharged ? T.tr("Full") : "" } }
    SetCharge {}
    SetCard { icon: "system-lock-screen"; title: T.tr("When you are away"); sub: T.tr("A film or a call keeps the computer awake."); visible: pg.st !== null
        SetLine { visible: pg.battery !== null; text: T.tr("These times count"); SetChoice { model: [["AC", T.tr("Plugged in")], ["Battery", T.tr("On battery")], ["LowBattery", T.tr("Battery low")]]; value: pg.st?.profile; onPick: v => pg.look(v) } }
        When { key: "dark"; list: [300, 600, 900, 1800, 0]; text: T.tr("Turn the screen off") }
        When { visible: pg.st?.dark > 0; key: "darklocked"; list: [0, 20, 60, 300]; none: T.tr("At once"); text: T.tr("Turn the locked screen off") }
        When { visible: pg.st?.canSleep === true || pg.st?.sleep > 0; key: "sleep"; list: [900, 1800, 3600, 7200, 0]; text: T.tr("Go to sleep"); sub: pg.st?.action > 1 ? T.tr("Set to something other than sleep in Plasma") : "" }
        When { key: "lock"; list: [300, 600, 900, 1800, 0]; text: T.tr("Lock the screen"); sub: pg.battery ? T.tr("The same with and without the cable") : "" } }
    SetCard { icon: "preferences-system-performance"; title: T.tr("Speed and power use"); visible: pg.profiles
        SetLine { text: T.tr("How the computer works"); sub: PowerProfiles.profile === PowerProfile.PowerSaver ? T.tr("Uses little power. Programs react much slower.") : PowerProfiles.profile === PowerProfile.Performance ? T.tr("Reacts at once. Uses more power.") : T.tr("Nearly as fast, and calmer when there is little to do."); SetChoice {
            Layout.maximumWidth: 420; value: PowerProfiles.profile; onPick: v => PowerProfiles.profile = v
            model: [[PowerProfile.PowerSaver, T.tr("Power saving")], [PowerProfile.Balanced, T.tr("Balanced")], ...(PowerProfiles.hasPerformanceProfile ? [[PowerProfile.Performance, T.tr("Performance")]] : [])] } } }

    // ---- programs that start with the session
    property var starts: []
    property bool parts: false      // those that came with the system are on show too
    readonly property int hiding: starts.filter(s => s.system).length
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
        Repeater { model: pg.starts.filter(s => pg.parts || !s.system); SetLine {
            required property var modelData
            icon: modelData.icon || "application-x-executable"; text: modelData.name; sub: modelData.system ? modelData.about : ""
            SetPill { visible: modelData.mine; text: T.tr("Remove"); onHit: { pg.starts = pg.starts.filter(x => x.id !== modelData.id); pg.change("drop", modelData.id) } }
            SetSwitch { name: modelData.name; on: modelData.on; onHit: pg.flip(modelData) } } }
        SetLine { visible: pg.hiding > 0; text: T.tr("Parts of the system"); sub: T.tr("They came with it and do small things in the background. Better leave them on."); SetPill { text: pg.parts ? T.tr("Hide") : T.tr("Show") + " (" + pg.hiding + ")"; Accessible.name: text + ": " + T.tr("Parts of the system"); onHit: pg.parts = !pg.parts } }
    }
}
