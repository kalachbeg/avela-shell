import QtCore
import QtQuick
import QtQuick.Window
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasma5support as P5
import org.kde.plasma.private.volume as Vol
import org.kde.bluezqt as BluezQt
import org.kde.plasma.networkmanagement as Net
import org.kde.plasma.private.brightnesscontrolplugin as Bri
import org.kde.notificationmanager as Noti
import "I18n.js" as T

Window {
    id: win
    width: 980; height: 680; minimumWidth: 760; minimumHeight: 520
    visible: false; title: T.tr("Settings")
    readonly property color bg: Qt.alpha(Kirigami.Theme.backgroundColor, 1)
    readonly property color fg: Kirigami.Theme.textColor
    readonly property color dim: Qt.alpha(fg, .65)
    readonly property color accent: Qt.darker(Kirigami.Theme.focusColor, 1.12)
    readonly property color dark: { const l = bright(accent) + .05; return l / (bright("#1f1a16") + .05) >= (bright("#f7f5f1") + .05) / l ? "#1f1a16" : "#f7f5f1" }      // text on the accent, the one that is easier to read
    function bright(c) { const f = x => x <= .04045 ? x / 12.92 : Math.pow((x + .055) / 1.055, 2.4), q = Qt.color(c); return .2126 * f(q.r) + .7152 * f(q.g) + .0722 * f(q.b) }
    readonly property color card: Qt.alpha(fg, .06)
    color: bg

    // ---- data
    readonly property string share: "'" + StandardPaths.writableLocation(StandardPaths.HomeLocation).toString().replace("file://", "") + "/.local/share/'"
    property var s: ({ screens: [], info: [], modules: [], layouts: "" })
    property var ui: ({ bar: "full", dock: "always", weather: "off" })
    property int pending: 0
    property int serial: 0
    P5.DataSource { id: sh; engine: "executable"
        onNewData: (src, d) => { disconnectSource(src); const o = d.stdout.trim(); try {
            if (src.indexOf("bin/avela all") > 0) win.s = JSON.parse(o); else if (src.indexOf("bin/avela status") > 0 && win.pending === 0) win.ui = JSON.parse(o); else if (src.indexOf("#act") > 0) { if (--win.pending === 0) win.reload() } } catch (e) { console.warn(e) } } }
    // "; :" keeps the shell in between, so a change is finished even if the window closes
    function run(c) { sh.connectSource(c + "; : #" + (++serial)) }
    function act(key, value) { ui = Object.assign({}, ui, { [key]: value }); pending++; sh.connectSource(share + "avela/bin/avela " + key + " " + value + "; : #act" + (++serial)) }
    function set(k, v) { const n = Object.assign({}, s); n[k] = typeof s[k] === "string" ? String(v) : v; s = n; run(share + "avela/bin/avela set " + k + " " + v) }
    function launch(c) { run("systemd-run --user --collect --quiet " + c) }      // stays open after this window closes
    function kcm(m) { launch("systemsettings " + m) }
    function fold(t) { return t.toLowerCase().replace(/\u0307/g, "").replace(/ı/g, "i") }      // Turkish i
    readonly property var found: s.modules.filter(m => !q.text || fold(m[0] + m[1] + m[2]).indexOf(fold(q.text)) >= 0)
    function reload() { run(share + "avela/bin/avela status") }
    Component.onCompleted: { Qt.application.domain = "avela.local"; visible = true; reload(); run(share + "avela/bin/avela all"); const i = Qt.application.arguments.indexOf("page"); if (i >= 0) page = Number(Qt.application.arguments[i + 1]) }

    Bri.ScreenBrightnessControl { id: bri; isSilent: true }
    Net.Handler { id: net }
    Net.NetworkStatus { id: netStatus }
    Net.EnabledConnections { id: enabledCon }
    Net.AvailableDevices { id: netDev }
    Noti.Settings { id: noti }
    property date now: new Date()
    readonly property bool dnd: { const u = noti.notificationsInhibitedUntil; return !isNaN(u.getTime()) && u > now }

    property int page: 0
    readonly property var pages: [["preferences-desktop-color", T.tr("Appearance")], ["preferences-desktop-sound", T.tr("Sound")], ["video-display", T.tr("Display")], ["preferences-system-network", T.tr("Network")], ["preferences-system-bluetooth", "Bluetooth"], ["input-mouse", T.tr("Mouse and keyboard")], ["preferences-desktop-notification", T.tr("Notifications")], ["preferences-system-power-management", T.tr("Power and lock")], ["computer", T.tr("System")], ["preferences-system", T.tr("All settings")]]

    // ---- building blocks
    component Card: Rectangle { default property alias content: cc.data; property string title: ""
        Layout.fillWidth: true; implicitHeight: cc.implicitHeight + 32 + (title ? 26 : 0); radius: 18; color: win.card
        Text { visible: parent.title !== ""; x: 18; y: 14; text: parent.title; color: win.dim; font.pixelSize: 12; font.weight: Font.DemiBold }
        ColumnLayout { id: cc; x: 18; y: parent.title ? 40 : 16; width: parent.width - 36; spacing: 14 } }
    component Line: RowLayout { id: line; property string text; property string sub: ""; Layout.fillWidth: true; spacing: 12
        ColumnLayout { spacing: 1; Layout.fillWidth: true
            Text { text: line.text; color: win.fg; font.pixelSize: 14; Layout.fillWidth: true; elide: Text.ElideRight; textFormat: Text.PlainText }
            Text { visible: line.sub !== ""; text: line.sub; color: win.dim; font.pixelSize: 12; Layout.fillWidth: true; wrapMode: Text.WordWrap; textFormat: Text.PlainText } } }
    component Switch: Rectangle { id: sw; property bool on; property bool usable: true; signal hit()
        implicitWidth: 46; implicitHeight: 26; radius: 13; opacity: usable ? 1 : .4; color: on ? win.accent : Qt.alpha(win.fg, .2); Behavior on color { ColorAnimation { duration: 130 } }
        activeFocusOnTab: true; Accessible.role: Accessible.CheckBox; Accessible.checked: on; Keys.onSpacePressed: if (usable) hit(); border.width: activeFocus ? 2 : 0; border.color: win.fg
        Rectangle { x: sw.on ? 23 : 3; anchors.verticalCenter: parent.verticalCenter; width: 20; height: 20; radius: 10; color: sw.on ? win.dark : win.fg; Behavior on x { NumberAnimation { duration: 130; easing.type: Easing.OutCubic } } }
        MouseArea { anchors.fill: parent; enabled: sw.usable; cursorShape: Qt.PointingHandCursor; onClicked: sw.hit() } }
    component Pill: Rectangle { id: pl; property string text; property bool on: false; signal hit()
        implicitWidth: pt.implicitWidth + 28; implicitHeight: 32; radius: 16; color: on ? win.accent : pm.containsMouse ? Qt.alpha(win.fg, .18) : Qt.alpha(win.fg, .1); Behavior on color { ColorAnimation { duration: 120 } }
        activeFocusOnTab: true; Accessible.role: Accessible.Button; Accessible.name: text; Keys.onSpacePressed: hit(); Keys.onReturnPressed: hit(); border.width: activeFocus ? 2 : 0; border.color: win.fg
        Text { id: pt; anchors.centerIn: parent; text: pl.text; color: pl.on ? win.dark : win.fg; font.pixelSize: 13; font.weight: Font.DemiBold }
        MouseArea { id: pm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: pl.hit() } }
    component Choice: RowLayout { id: ch; property var model: []; property string value; signal pick(string v); spacing: 6
        Repeater { model: ch.model; Pill { required property var modelData; text: modelData[1]; on: ch.value === modelData[0]; onHit: if (!on) ch.pick(modelData[0]) } } }
    component Slide: Item { id: sl; property real value; property string label: Math.round(shown * 100) + "%"; property bool live: true; signal moved(real v); readonly property real shown: dr.pressed ? dr.v : value
        Layout.fillWidth: true; implicitHeight: 30
        Rectangle { anchors.verticalCenter: parent.verticalCenter; width: parent.width - 64; height: 8; radius: 4; color: Qt.alpha(win.fg, .14); Rectangle { width: parent.width * Math.max(0, Math.min(1, sl.shown)); height: 8; radius: 4; color: win.accent } }
        Rectangle { x: (parent.width - 64) * Math.max(0, Math.min(1, sl.shown)) - 10; anchors.verticalCenter: parent.verticalCenter; width: 20; height: 20; radius: 10; color: win.fg }
        Text { anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; text: sl.label; color: win.dim; font.pixelSize: 12; font.features: { "tnum": 1 } }
        MouseArea { id: dr; property real v: 0; width: parent.width - 54; height: parent.height; preventStealing: true; function at(x) { return Math.max(0, Math.min(1, x / (sl.width - 64))) }
            onPressed: e => { v = at(e.x); if (sl.live) sl.moved(v) } onPositionChanged: e => { v = at(e.x); if (sl.live) sl.moved(v) } onReleased: if (!sl.live) sl.moved(v) } }
    component More: Pill { property string to; visible: win.s.modules.length === 0 || win.s.modules.some(m => m[0] === to); onHit: win.kcm(to); Layout.alignment: Qt.AlignLeft }
    component Page: Flickable { id: pg; default property alias content: pc.data; property bool wide: false; clip: true; contentHeight: pc.implicitHeight + 40; boundsBehavior: Flickable.StopAtBounds
        ColumnLayout { id: pc; width: Math.min(pg.width - 48, 680); x: 24; y: 4; spacing: 14 } }
    component VolRow: ColumnLayout { id: vr; property var dev; property string icon; Layout.fillWidth: true; spacing: 4
        Slide { value: vr.dev ? vr.dev.volume / Vol.PulseAudio.NormalVolume : 0; onMoved: v => { if (vr.dev) { vr.dev.volume = Math.round(v * Vol.PulseAudio.NormalVolume); if (v > 0) vr.dev.muted = false } } } }

    // ---- sidebar
    Rectangle { id: side; width: 230; height: parent.height; color: Qt.alpha(win.fg, .035)
        Rectangle { id: find; x: 14; y: 16; width: parent.width - 28; height: 36; radius: 18; color: Qt.alpha(win.fg, .08); border.width: q.activeFocus ? 1 : 0; border.color: win.accent
            Kirigami.Icon { x: 12; anchors.verticalCenter: parent.verticalCenter; width: 16; height: 16; source: "search-symbolic"; isMask: true; color: win.dim }
            TextInput { id: q; anchors.fill: parent; anchors.leftMargin: 36; anchors.rightMargin: 12; verticalAlignment: TextInput.AlignVCenter; color: win.fg; font.pixelSize: 13; clip: true; selectByMouse: true; focus: true; onTextChanged: if (text) win.page = 9; Keys.onEscapePressed: text = ""; Keys.onReturnPressed: if (text && win.found.length) win.kcm(win.found[0][0]); Keys.onEnterPressed: if (text && win.found.length) win.kcm(win.found[0][0])
                Text { anchors.verticalCenter: parent.verticalCenter; text: T.tr("Search settings"); color: win.dim; font.pixelSize: 13; visible: !q.text } } }
        Column { x: 10; y: 66; width: parent.width - 20; spacing: 2
            Repeater { model: win.pages
                Rectangle { id: nav; required property var modelData; required property int index; width: parent.width; height: 42; radius: 12; activeFocusOnTab: true; Accessible.role: Accessible.Button; Accessible.name: modelData[1]; Keys.onSpacePressed: { q.text = ""; win.page = index } Keys.onReturnPressed: { q.text = ""; win.page = index } border.width: activeFocus ? 2 : 0; border.color: win.fg; color: win.page === index ? Qt.alpha(win.accent, .32) : nm.containsMouse ? Qt.alpha(win.fg, .06) : "transparent"
                    Kirigami.Icon { x: 12; anchors.verticalCenter: parent.verticalCenter; width: 22; height: 22; source: nav.modelData[0] }
                    Text { x: 46; anchors.verticalCenter: parent.verticalCenter; text: nav.modelData[1]; color: win.fg; font.pixelSize: 14; font.weight: win.page === nav.index ? Font.DemiBold : Font.Normal }
                    MouseArea { id: nm; anchors.fill: parent; hoverEnabled: true; onClicked: { q.text = ""; win.page = nav.index } } } } } }

    Text { id: head; x: side.width + 24; y: 22; text: win.pages[win.page][1]; color: win.fg; font.pixelSize: 24; font.weight: Font.DemiBold }
    Loader { x: side.width; y: 70; width: parent.width - side.width; height: parent.height - 70; sourceComponent: [look, sound, screen, network, bluetooth, input, notifications, power, about, all][win.page] }

    Component { id: look; Page {
        Card { ColorPicker { id: picker; Layout.fillWidth: true; big: true; fg: win.fg; dim: win.dim; accent: win.accent; Connections { target: win; function onActiveChanged() { if (win.active) picker.refresh() } } } }
        Card { title: T.tr("Desktop")
            Line { text: T.tr("Top bar"); sub: T.tr("Hidden appears when the pointer reaches the screen edge."); Choice { model: [["full", T.tr("Bar")], ["hidden", T.tr("Hidden")]]; value: win.ui.bar; onPick: v => win.act("bar", v) } }
            Line { text: T.tr("Dock"); sub: T.tr("Makes way when a window needs the space. The screen edge brings it back."); Choice { model: [["always", T.tr("Always")], ["away", T.tr("Makes way")], ["hidden", T.tr("Hidden")]]; value: win.ui.dock; onPick: v => win.act("dock", v) } }
            Line { text: T.tr("Weather on the desktop"); Choice { model: [["off", T.tr("Off")], ["snow", T.tr("Snow")], ["rain", T.tr("Rain")]]; value: win.ui.weather; onPick: v => win.act("weather", v) } }
            Line { text: T.tr("Wallpaper image"); Pill { text: T.tr("Change"); onHit: win.kcm("kcm_wallpaper") } } }
        Card { title: T.tr("Motion and clicks")
            Line { text: T.tr("Animations"); Choice { model: [["0", T.tr("None")], ["0.5", T.tr("Fast")], ["1", T.tr("Normal")], ["1.5", T.tr("Calm")]]; value: String(win.s.anim ?? "1"); onPick: v => win.set("anim", v) } }
            Line { text: T.tr("Open files with"); Choice { model: [["true", T.tr("One click")], ["false", T.tr("Double click")]]; value: win.s.single ?? "false"; onPick: v => win.set("single", v) } } }
        RowLayout { spacing: 8; More { text: T.tr("Icons"); to: "kcm_icons" } More { text: T.tr("Fonts"); to: "kcm_fonts" } More { text: T.tr("Cursors"); to: "kcm_cursortheme" } } } }

    component Devices: Repeater { id: dv; property var chosen
        delegate: Rectangle { required property var model; readonly property var obj: model.PulseObject; readonly property bool on: !!obj && obj["default"] === true; Layout.fillWidth: true; implicitHeight: 42; radius: 12; color: on ? Qt.alpha(win.accent, .32) : dm.containsMouse ? Qt.alpha(win.fg, .08) : Qt.alpha(win.fg, .04)
            Text { x: 14; width: parent.width - 28; anchors.verticalCenter: parent.verticalCenter; text: parent.model.Description ?? ""; textFormat: Text.PlainText; elide: Text.ElideRight; color: win.fg; font.pixelSize: 13; font.weight: parent.on ? Font.DemiBold : Font.Normal }
            MouseArea { id: dm; anchors.fill: parent; hoverEnabled: true; onClicked: if (parent.obj) parent.obj["default"] = true } } }
    Component { id: sound; Page {
        Card { title: T.tr("Playback"); VolRow { dev: Vol.PreferredDevice.sink } Devices { model: Vol.PulseObjectFilterModel { filterOutInactiveDevices: true; sourceModel: Vol.SinkModel { } } } }
        Card { title: T.tr("Microphone"); VolRow { dev: Vol.Server.defaultSource } Devices { model: Vol.PulseObjectFilterModel { filterOutInactiveDevices: true; sourceModel: Vol.SourceModel { } } } }
        More { text: T.tr("Advanced"); to: "kcm_pulseaudio" } } }

    Component { id: screen; Page {
        Card { title: T.tr("Brightness"); Repeater { model: bri.displays; Slide { required property var model; value: model.maxBrightness > 0 ? model.brightness / model.maxBrightness : 0; onMoved: v => bri.setBrightness(model.displayName, Math.max(1, Math.round(v * model.maxBrightness))) } } }
        Card { title: T.tr("Night light")
            Line { text: T.tr("Warmer colours"); sub: T.tr("Easier on the eyes in the evening"); Switch { on: win.s.night === "true"; onHit: win.set("night", !on) } }
            Line { text: T.tr("When"); Choice { model: [["DarkLight", T.tr("At night")], ["Constant", T.tr("Always")]]; value: win.s.nightmode ?? ""; onPick: v => win.set("nightmode", v) } }
            Line { text: T.tr("Strength"); Choice { model: [["5200", T.tr("Light")], ["4500", T.tr("Medium")], ["3500", T.tr("Strong")]]; value: Number(win.s.nighttemp ?? 4500) > 4850 ? "5200" : Number(win.s.nighttemp ?? 4500) > 4000 ? "4500" : "3500"; onPick: v => win.set("nighttemp", v) } } }
        Card { title: T.tr("Screens"); Repeater { model: win.s.screens; Line { required property var modelData; text: modelData.name; sub: modelData.mode.replace("@", " · ") + " Hz · " + T.tr("scale") + " " + Math.round(modelData.scale * 100) + "%"; Pill { text: T.tr("Change"); onHit: win.kcm("kcm_kscreen") } } } } } }

    Component { id: network; Page {
        Card { Line { text: T.tr("Connection"); sub: netStatus.activeConnections || T.tr("Not connected") }
            Line { text: "Wi-Fi"; sub: netDev.wirelessDeviceAvailable ? "" : T.tr("No adapter found"); Switch { usable: netDev.wirelessDeviceAvailable; on: usable && enabledCon.wirelessEnabled; onHit: net.enableWireless(!enabledCon.wirelessEnabled) } } }
        RowLayout { spacing: 8; More { text: T.tr("Networks and passwords"); to: "kcm_networkmanagement" } More { text: T.tr("Firewall"); to: "kcm_firewall" } More { text: T.tr("Proxy"); to: "kcm_proxy" } } } }

    Component { id: bluetooth; Page {
        Card { Line { text: "Bluetooth"; Switch { on: BluezQt.Manager.bluetoothOperational; onHit: { const n = !on; BluezQt.Manager.bluetoothBlocked = !n; for (const a of BluezQt.Manager.adapters) a.powered = n } } } }
        Card { title: T.tr("Devices"); visible: BluezQt.Manager.bluetoothOperational
            Repeater { model: BluezQt.DevicesModel { }
                Line { required property var model; readonly property var dev: model.Device; visible: model.Paired ?? false; text: model.Name ?? ""; sub: model.Connected ? T.tr("Connected") : T.tr("Not connected"); Pill { text: parent.model.Connected ? T.tr("Disconnect") : T.tr("Connect"); onHit: parent.model.Connected ? parent.dev.disconnectFromDevice() : parent.dev.connectToDevice() } } }
            Pill { text: T.tr("Add device"); onHit: win.launch("bluedevil-wizard") } }
        More { text: T.tr("Advanced"); to: "kcm_bluetooth" } } }

    Component { id: input; Page {
        Card { title: T.tr("Mouse")
            Line { text: T.tr("Speed") } Slide { live: false; value: ((win.s.mousespeed ?? 0) + 1) / 2; label: Math.round(shown * 100) + "%"; onMoved: v => win.set("mousespeed", (v * 2 - 1).toFixed(2)) }
            Line { text: T.tr("Acceleration"); sub: T.tr("Turn off for even movement in games"); Switch { on: !(win.s.mouseflat ?? false); onHit: win.set("mouseflat", on) } }
            Line { text: T.tr("Natural scrolling"); sub: T.tr("Content follows the finger, as on a phone"); Switch { on: win.s.mousenatural ?? false; onHit: win.set("mousenatural", !on) } } }
        Card { title: T.tr("Keyboard"); Line { text: T.tr("Language"); sub: win.s.layouts.toUpperCase().split(",").join(", "); Pill { text: T.tr("Change"); onHit: win.kcm("kcm_keyboard") } } }
        RowLayout { spacing: 8; More { text: T.tr("Shortcuts"); to: "kcm_keys" } More { text: T.tr("Game controller"); to: "kcm_gamecontroller" } More { text: T.tr("Mouse, advanced"); to: "kcm_mouse" } } } }

    Component { id: notifications; Page {
        Card { Line { text: T.tr("Do not disturb"); sub: T.tr("No messages appear until you turn it off"); Switch { on: win.dnd; onHit: { if (win.dnd) noti.notificationsInhibitedUntil = undefined; else { const d = new Date(); d.setFullYear(d.getFullYear() + 1); noti.notificationsInhibitedUntil = d } noti.save(); win.now = new Date() } } }
            Line { text: T.tr("Show messages"); Choice { model: [["CloseToWidget", T.tr("Automatic")], ["TopCenter", T.tr("Top")], ["TopRight", T.tr("Right")], ["BottomRight", T.tr("Bottom")]]; value: win.s.popup ?? ""; onPick: v => win.set("popup", v) } } }
        More { text: T.tr("Messages per application"); to: "kcm_notifications" } } }

    Component { id: power; Page {
        Card { title: T.tr("When you are away")
            Line { text: T.tr("Turn off the screen after"); Choice { model: [["300", "5 min"], ["600", "10 min"], ["1800", "30 min"], ["-1", T.tr("Never")]]; value: win.s.screenoff ?? ""; onPick: v => win.set("screenoff", v) } }
            Line { text: T.tr("Sleep"); sub: T.tr("The computer sleeps when not in use"); Switch { on: win.s.suspend === "1"; onHit: win.set("suspend", on ? 0 : 1) } }
            Line { visible: win.s.suspend === "1"; text: T.tr("Sleep after"); Choice { model: [["900", "15 min"], ["1800", "30 min"], ["3600", T.tr("1 hour")]]; value: win.s.suspendsec ?? ""; onPick: v => win.set("suspendsec", v) } }
            Line { text: T.tr("Lock the screen automatically"); Switch { on: win.s.autolock === "true"; onHit: win.set("autolock", !on) } } }
        RowLayout { spacing: 8; More { text: T.tr("Power, advanced"); to: "kcm_powerdevilprofilesconfig" } More { text: T.tr("Lock screen"); to: "kcm_screenlocker" } More { text: T.tr("Autostart"); to: "kcm_autostart" } } } }

    Component { id: about; Page {
        Card { Repeater { model: win.s.info; RowLayout { id: ir; required property var modelData; visible: modelData[1] !== ""; Layout.fillWidth: true; Text { text: T.tr(ir.modelData[0]); color: win.dim; font.pixelSize: 13; Layout.preferredWidth: 130 } Text { text: ir.modelData[1]; color: win.fg; font.pixelSize: 13; Layout.fillWidth: true; elide: Text.ElideRight; textFormat: Text.PlainText } } } }
        Card { title: T.tr("Your desktop from before")
            Line { text: T.tr("Back to my old desktop"); sub: T.tr("Avela stays and is one click away. It tells you first what will happen"); Pill { text: T.tr("Go back"); onHit: win.run(win.share + "avela/way-back/lib/old.sh window back") } }
            Line { text: T.tr("Back to my old desktop, without Avela"); sub: T.tr("Avela is taken off the computer. It asks twice"); Pill { text: T.tr("Remove Avela"); onHit: win.run(win.share + "avela/way-back/lib/old.sh window away") } } }
        Flow { Layout.fillWidth: true; spacing: 8; Pill { text: T.tr("Check for updates"); onHit: win.launch("plasma-discover --mode update") } More { text: T.tr("Default applications"); to: "kcm_componentchooser" } More { text: T.tr("Date and time"); to: "kcm_clock" } More { text: T.tr("Language"); to: "kcm_regionandlang" } } } }

    Component { id: all; Page {
        Repeater { model: win.found
            Rectangle { id: am; required property var modelData; Layout.fillWidth: true; implicitHeight: 50; radius: 12; color: ah.containsMouse ? Qt.alpha(win.fg, .1) : win.card
                Kirigami.Icon { x: 14; anchors.verticalCenter: parent.verticalCenter; width: 22; height: 22; source: am.modelData[3] }
                Column { x: 48; width: parent.width - 64; anchors.verticalCenter: parent.verticalCenter
                    Text { width: parent.width; text: am.modelData[1]; color: win.fg; font.pixelSize: 13; elide: Text.ElideRight; textFormat: Text.PlainText }
                    Text { width: parent.width; visible: text !== ""; text: am.modelData[2]; color: win.dim; font.pixelSize: 11; elide: Text.ElideRight; textFormat: Text.PlainText } }
                MouseArea { id: ah; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: win.kcm(am.modelData[0]) } } } } }
}
