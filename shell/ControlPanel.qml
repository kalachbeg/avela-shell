import QtCore
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasma5support as P5
import org.kde.plasma.private.volume as Vol
import org.kde.bluezqt as BluezQt
import org.kde.plasma.networkmanagement as Net
import org.kde.plasma.private.brightnesscontrolplugin as Bri
import org.kde.plasma.private.mpris as Mpris
import org.kde.notificationmanager as Noti
import "I18n.js" as T

// The control panel. Shown by the top bar widget.
Item {
    id: root
    signal done()
    property bool active: false
    implicitWidth: 344; implicitHeight: col.implicitHeight
    readonly property color fg: Kirigami.Theme.textColor
    readonly property color dim: Qt.alpha(fg, .68)
    readonly property color accent: Qt.darker(Kirigami.Theme.focusColor, 1.12)
    readonly property color dark: { const l = bright(accent) + .05; return l / (bright("#1f1a16") + .05) >= (bright("#f7f5f1") + .05) / l ? "#1f1a16" : "#f7f5f1" }      // text on the accent, the one that is easier to read
    function bright(c) { const f = x => x <= .04045 ? x / 12.92 : Math.pow((x + .055) / 1.055, 2.4), q = Qt.color(c); return .2126 * f(q.r) + .7152 * f(q.g) + .0722 * f(q.b) }

    // ---- sound
    readonly property var sink: Vol.PreferredDevice.sink

    readonly property var source: Vol.Server.defaultSource
    function pct(o) { return o ? Math.round(o.volume / Vol.PulseAudio.NormalVolume * 100) : 0 }
    function setVol(o, f) { if (!o) return; o.volume = Math.round(Math.max(0, Math.min(1, f)) * Vol.PulseAudio.NormalVolume); if (f > 0 && o.muted) o.muted = false }
    readonly property string volIcon: !sink || sink.muted || pct(sink) === 0 ? "audio-volume-muted" : pct(sink) < 34 ? "audio-volume-low" : pct(sink) < 67 ? "audio-volume-medium" : "audio-volume-high"

    // ---- bluetooth
    readonly property var bt: BluezQt.Manager
    readonly property bool btOn: bt.bluetoothOperational
    readonly property string btNames: { const n = []; for (const d of bt.devices) if (d.connected) n.push(d.name); return n.join(", ") }
    function toggleBt() {
        const on = !btOn
        bt.bluetoothBlocked = !on
        for (const a of bt.adapters) a.powered = on
    }

    // ---- network
    Net.Handler { id: net }
    Net.EnabledConnections { id: enabledCon }
    Net.AvailableDevices { id: netDev }
    Net.WirelessStatus { id: wifi }

    // ---- brightness
    Bri.ScreenBrightnessControl { id: bri; isSilent: true }

    // ---- do not disturb
    Noti.Settings { id: noti }
    property date now: new Date()
    Timer { interval: 30000; running: true; repeat: true; onTriggered: root.now = new Date() }
    readonly property bool dnd: { const u = noti.notificationsInhibitedUntil; return !isNaN(u.getTime()) && u > now }
    function toggleDnd() {
        if (dnd) noti.notificationsInhibitedUntil = undefined
        else { const d = new Date(); d.setFullYear(d.getFullYear() + 1); noti.notificationsInhibitedUntil = d }
        noti.save(); now = new Date()
    }

    // ---- commands and state
    readonly property string home: StandardPaths.writableLocation(StandardPaths.HomeLocation).toString().replace("file://", "")
    readonly property string share: "'" + home + "/.local/share/'"
    property var ui: ({ bar: "full", weather: "off", night: "false" })
    property int pending: 0
    property int serial: 0
    readonly property bool night: ui.night === "true"
    P5.DataSource {
        id: sh; engine: "executable"
        onNewData: (src, data) => {
            disconnectSource(src)
            const o = data.stdout.trim()
            try { if (src.indexOf("#act") > 0) { if (--root.pending === 0) root.refresh() } else if (src.indexOf("bin/avela status") > 0 && root.pending === 0) root.ui = JSON.parse(o) } catch (e) { console.warn("panel:", e) }
        }
    }
    function run(c) { sh.connectSource(c + " #" + (++serial)) }
    function act(key, value) { ui = Object.assign({}, ui, { [key]: value }); pending++; sh.connectSource(share + "avela/bin/avela " + key + " " + value + " #act" + (++serial)) }
    function refresh() { run(share + "avela/bin/avela status"); picker.refresh() }
    function open(cmd) { run((/^(busctl|loginctl)/.test(cmd) ? "" : "systemd-run --user --collect --quiet ") + cmd); root.done() }     // outside this process, so it outlives the panel
    function toggleNight() { run("kwriteconfig6 --notify --file kwinrc --group NightColor --key Active " + !night); ui = Object.assign({}, ui, { night: String(!night) }) }
    onActiveChanged: if (active) { now = new Date(); refresh() }


    // ---- music
    Mpris.Mpris2Model { id: mpris }
    readonly property var player: mpris.currentPlayer

    component Chip: Rectangle {
        id: chip
        property string text; property bool on: false
        signal hit()
        implicitWidth: ct.implicitWidth + 22; implicitHeight: 26; radius: 13; border { width: activeFocus ? 2 : 0; color: root.fg }
        activeFocusOnTab: true; Accessible.role: Accessible.RadioButton; Accessible.name: text; Accessible.checkable: true; Accessible.checked: on; Accessible.onPressAction: hit(); Keys.onSpacePressed: hit(); Keys.onReturnPressed: hit(); Keys.onEnterPressed: hit()
        color: on ? root.accent : cm.containsMouse ? Qt.alpha(root.fg, .2) : Qt.alpha(root.fg, .12)
        Behavior on color { ColorAnimation { duration: 120 } }
        Text { id: ct; anchors.centerIn: parent; text: chip.text; color: chip.on ? root.dark : root.fg; font.pixelSize: 11; font.weight: Font.DemiBold }
        MouseArea { id: cm; anchors.fill: parent; hoverEnabled: true; onClicked: chip.hit() }
    }

    component Tile: Rectangle {
        id: tile
        property string icon; property string title; property string sub; property bool on: false; property bool usable: true
        signal toggled(); signal more()
        Layout.fillWidth: true; Layout.preferredHeight: 58; radius: 16; border { width: activeFocus ? 2 : 0; color: root.fg }
        function flip() { if (usable) toggled() }
        activeFocusOnTab: true; Accessible.role: Accessible.CheckBox; Accessible.name: title; Accessible.description: sub; Accessible.checkable: true; Accessible.checked: on
        Accessible.onPressAction: flip(); Accessible.onToggleAction: flip(); Keys.onSpacePressed: flip(); Keys.onReturnPressed: flip(); Keys.onEnterPressed: flip(); Keys.onMenuPressed: more()
        color: on ? root.accent : Qt.alpha(root.fg, .12)
        opacity: usable ? 1 : .45
        Behavior on color { ColorAnimation { duration: 140 } }
        Rectangle { anchors.fill: parent; radius: 16; color: root.fg; opacity: ma.containsMouse && tile.usable ? .06 : 0 }
        Kirigami.Icon { id: ic; x: 14; anchors.verticalCenter: parent.verticalCenter; width: 22; height: 22; source: tile.icon; isMask: true; color: tile.on ? root.dark : root.fg }
        Column {
            anchors.left: ic.right; anchors.leftMargin: 11; anchors.right: parent.right; anchors.rightMargin: 10; anchors.verticalCenter: parent.verticalCenter
            Text { width: parent.width; text: tile.title; color: tile.on ? root.dark : root.fg; font.pixelSize: 13; font.weight: Font.DemiBold; elide: Text.ElideRight; textFormat: Text.PlainText }
            Text { width: parent.width; text: tile.sub; color: tile.on ? Qt.alpha(root.dark, .8) : root.dim; font.pixelSize: 11; elide: Text.ElideRight; textFormat: Text.PlainText }
        }
        MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.RightButton; onClicked: e => { if (e.button === Qt.RightButton) tile.more(); else if (tile.usable) tile.toggled() } }
    }

    component Bar: Item {
        id: bar
        property string icon; property string name; property real value: 0; property bool muted: false; property bool clickable: false
        signal moved(real v); signal iconClicked()
        Layout.fillWidth: true; Layout.preferredHeight: 36
        readonly property real shown: drag.pressed ? drag.v : value
        function by(d) { moved(Math.max(0, Math.min(1, value + d))) }
        activeFocusOnTab: true; Accessible.role: Accessible.Slider; Accessible.name: name; Accessible.description: Math.round(shown * 100) + "%" + (muted ? ", " + T.tr("Muted") : ""); Accessible.onIncreaseAction: by(.05); Accessible.onDecreaseAction: by(-.05)
        Keys.onRightPressed: by(.05); Keys.onUpPressed: by(.05); Keys.onLeftPressed: by(-.05); Keys.onDownPressed: by(-.05); Keys.onSpacePressed: if (clickable) iconClicked()
        Rectangle {
            id: track; anchors.fill: parent; radius: 12; color: Qt.alpha(root.fg, .12); clip: true
            Rectangle { height: parent.height; radius: 12; width: Math.max(36, parent.width * Math.min(1, bar.shown)); color: bar.muted ? Qt.alpha(root.fg, .3) : root.accent }
        }
        Kirigami.Icon { x: 10; anchors.verticalCenter: parent.verticalCenter; width: 18; height: 18; source: bar.icon; isMask: true; color: bar.muted ? root.fg : root.dark }
        Text { anchors.right: parent.right; anchors.rightMargin: 12; anchors.verticalCenter: parent.verticalCenter; text: Math.round(bar.shown * 100) + "%"; color: bar.shown > .88 && !bar.muted ? root.dark : root.fg; font.pixelSize: 12; font.features: { "tnum": 1 } }
        Rectangle { anchors.fill: parent; radius: 12; color: "transparent"; border { width: bar.activeFocus ? 2 : 0; color: root.fg } }
        MouseArea {
            id: drag; anchors.fill: parent; property real v: 0; property int sum: 0; property bool onIcon: false
            function at(x) { return Math.max(0, Math.min(1, x / width)) }
            onPressed: e => { onIcon = bar.clickable && e.x < 34; v = onIcon ? bar.value : at(e.x); if (!onIcon) bar.moved(v) }
            onPositionChanged: e => { if (!onIcon) { v = at(e.x); bar.moved(v) } }
            onReleased: if (onIcon) bar.iconClicked()
            onWheel: e => { sum += e.angleDelta.y; const n = Math.trunc(sum / 120); if (n) { sum -= n * 120; bar.by(n * .05) } }      // touchpads send many small steps
        }
    }

    component Round: Rectangle {
        id: rb
        property string icon; property string tip
        signal hit()
        width: 36; height: 36; radius: 18; color: rm.containsMouse ? Qt.alpha(root.fg, .2) : Qt.alpha(root.fg, .12); border { width: activeFocus ? 2 : 0; color: root.fg }
        activeFocusOnTab: true; Accessible.role: Accessible.Button; Accessible.name: tip; Accessible.onPressAction: hit(); Keys.onSpacePressed: hit(); Keys.onReturnPressed: hit(); Keys.onEnterPressed: hit()
        Kirigami.Icon { anchors.centerIn: parent; width: 18; height: 18; source: rb.icon; isMask: true; color: root.fg }
        MouseArea { id: rm; anchors.fill: parent; hoverEnabled: true; onClicked: rb.hit() }
        QQC2.ToolTip.text: rb.tip; QQC2.ToolTip.visible: rm.containsMouse || rb.activeFocus; QQC2.ToolTip.delay: 600
    }

    ColumnLayout {
        id: col; width: parent.width; spacing: 10

        GridLayout {
            Layout.fillWidth: true; columns: 2; columnSpacing: 10; rowSpacing: 10; uniformCellWidths: true
            Tile { icon: "network-wireless-symbolic"; title: "Wi-Fi"; usable: netDev.wirelessDeviceAvailable; on: usable && enabledCon.wirelessEnabled
                sub: !usable ? T.tr("No adapter") : !on ? T.tr("Off") : wifi.wifiSSID || T.tr("On"); onToggled: net.enableWireless(!enabledCon.wirelessEnabled); onMore: root.open("systemsettings kcm_networkmanagement") }
            Tile { icon: "network-bluetooth-symbolic"; title: "Bluetooth"; usable: root.bt.adapters.length > 0 || root.bt.bluetoothBlocked; on: root.btOn
                sub: !on ? T.tr("Off") : root.btNames || T.tr("On"); onToggled: root.toggleBt(); onMore: root.open("systemsettings kcm_bluetooth") }
            Tile { icon: root.dnd ? "notification-disabled-symbolic" : "notification-inactive-symbolic"; title: T.tr("Do not disturb"); on: root.dnd; sub: on ? T.tr("On") : T.tr("Off"); onToggled: root.toggleDnd(); onMore: root.open("systemsettings kcm_notifications") }
            Tile { icon: "redshift-status-on-symbolic"; title: T.tr("Night light"); on: root.night; sub: on ? T.tr("Warmer colours") : T.tr("Off"); onToggled: root.toggleNight(); onMore: root.open("systemsettings kcm_nightlight") }
        }

        Bar { visible: !!root.sink; name: T.tr("Volume"); icon: root.volIcon; clickable: true; value: root.sink ? root.sink.volume / Vol.PulseAudio.NormalVolume : 0; muted: root.sink?.muted ?? false; onMoved: v => root.setVol(root.sink, v); onIconClicked: root.sink.muted = !root.sink.muted }
        Bar { visible: !!root.source; name: T.tr("Microphone"); icon: muted ? "microphone-sensitivity-muted" : "microphone-sensitivity-high"; clickable: true; value: root.source ? root.source.volume / Vol.PulseAudio.NormalVolume : 0; muted: root.source?.muted ?? false; onMoved: v => root.setVol(root.source, v); onIconClicked: root.source.muted = !root.source.muted }
        Repeater {
            model: bri.displays
            Bar { required property var model; icon: "video-display-brightness"; name: T.tr("Brightness"); value: model.maxBrightness > 0 ? model.brightness / model.maxBrightness : 0; onMoved: v => bri.setBrightness(model.displayName, Math.max(1, Math.round(v * model.maxBrightness))) }
        }

        Rectangle {
            visible: !!root.player && !!root.player.track
            Layout.fillWidth: true; Layout.preferredHeight: 64; radius: 16; color: Qt.alpha(root.fg, .12)
            Rectangle { id: art; x: 9; anchors.verticalCenter: parent.verticalCenter; width: 46; height: 46; radius: 10; color: Qt.alpha(root.fg, .2); clip: true
                Kirigami.Icon { anchors.centerIn: parent; width: 26; height: 26; source: root.player?.iconName || "audio-x-generic"; visible: cover.status !== Image.Ready }
                Image { id: cover; anchors.fill: parent; source: root.player?.artUrl ?? ""; fillMode: Image.PreserveAspectCrop; asynchronous: true; sourceSize: Qt.size(92, 92) } }
            Column { anchors.left: art.right; anchors.leftMargin: 11; anchors.right: ctl.left; anchors.rightMargin: 8; anchors.verticalCenter: parent.verticalCenter
                Text { width: parent.width; text: root.player?.track ?? ""; color: root.fg; font.pixelSize: 13; font.weight: Font.DemiBold; elide: Text.ElideRight; textFormat: Text.PlainText }
                Text { width: parent.width; text: root.player?.artist ?? ""; color: root.dim; font.pixelSize: 11; elide: Text.ElideRight; textFormat: Text.PlainText } }
            Row { id: ctl; anchors.right: parent.right; anchors.rightMargin: 9; anchors.verticalCenter: parent.verticalCenter; spacing: 4
                Round { width: 30; height: 30; icon: "media-skip-backward-symbolic"; tip: T.tr("Previous"); opacity: root.player?.canGoPrevious ? 1 : .4; onHit: if (root.player?.canGoPrevious) root.player.Previous() }
                Round { width: 30; height: 30; icon: root.player?.playbackStatus === Mpris.PlaybackStatus.Playing ? "media-playback-pause-symbolic" : "media-playback-start-symbolic"; tip: T.tr("Play/pause"); onHit: root.player.PlayPause() }
                Round { width: 30; height: 30; icon: "media-skip-forward-symbolic"; tip: T.tr("Next"); opacity: root.player?.canGoNext ? 1 : .4; onHit: if (root.player?.canGoNext) root.player.Next() } }
        }

        ColorPicker { id: picker; Layout.fillWidth: true; fg: root.fg; dim: root.dim; accent: root.accent }
        RowLayout {
            Layout.fillWidth: true; spacing: 6
            Text { text: T.tr("Top bar"); color: root.dim; font.pixelSize: 11; Layout.fillWidth: true }
            Repeater { model: [["full", T.tr("Bar")], ["hidden", T.tr("Hidden")]]
                Chip { required property var modelData; text: modelData[1]; on: root.ui.bar === modelData[0]; onHit: if (!on) root.act("bar", modelData[0]) } }
        }
        RowLayout {
            Layout.fillWidth: true; spacing: 6
            Text { text: T.tr("Weather on the desktop"); color: root.dim; font.pixelSize: 11; Layout.fillWidth: true }
            Repeater { model: [["off", T.tr("Off")], ["snow", T.tr("Snow")], ["rain", T.tr("Rain")]]
                Chip { required property var modelData; text: modelData[1]; on: root.ui.weather === modelData[0]; onHit: if (!on) root.act("weather", modelData[0]) } }
        }

        RowLayout {
            Layout.fillWidth: true; spacing: 8
            Round { icon: "configure-symbolic"; tip: T.tr("Settings"); onHit: root.open(root.share + "avela/bin/avela settings") }
            Round { icon: "audio-card-symbolic"; tip: T.tr("Sound settings"); onHit: root.open("systemsettings kcm_pulseaudio") }
            Item { Layout.fillWidth: true }
            Round { icon: "system-lock-screen-symbolic"; tip: T.tr("Lock"); onHit: root.open("loginctl lock-session") }
            Round { icon: "system-reboot-symbolic"; tip: T.tr("Restart"); onHit: root.open("busctl --user call org.kde.LogoutPrompt /LogoutPrompt org.kde.LogoutPrompt promptReboot") }
            Round { icon: "system-shutdown-symbolic"; tip: T.tr("Shut down"); onHit: root.open("busctl --user call org.kde.LogoutPrompt /LogoutPrompt org.kde.LogoutPrompt promptShutDown") }
        }
    }
}
