import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.Mpris
import Quickshell.Wayland
import "I18n.js" as T

PanelWindow {
    id: win
    Pop { id: pop; win: win; name: "control"; onOpened: { win.sure = ""; Focus.asked = false; Colours.refresh(); Screens.look(); keys.forceActiveFocus() } }
    visible: pop.there
    WlrLayershell.namespace: "utility"
    BackgroundEffect.blurRegion: Region { item: pop.still ? box : null; radius: Theme.radius }
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: pop.on ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    mask: pop.mask
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"

    property string sure: ""
    readonly property var wifi: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var bt: Bluetooth.defaultAdapter
    readonly property var player: Mpris.players.values.find(p => p.isPlaying) ?? Mpris.players.values[0] ?? null
    function open(...cmd) { Ui.close(); Quickshell.execDetached(cmd) }
    function settings(page) { open(Prefs.folder + "/bin/avela", "settings", page) }
    function power(name, how) { if (sure === name) { Ui.close(); Windows.leave(how) } else sure = name }

    component Tile: Rectangle {
        id: tile
        property string icon; property string title; property string sub; property bool on: false; property bool usable: true
        signal toggled()
        signal more()
        Layout.fillWidth: true; Layout.preferredHeight: 58; radius: 16; opacity: usable ? 1 : .45
        color: on ? Theme.fill : Qt.alpha(Theme.ink, .12)
        Behavior on color { Tint {} }
        Accessible.role: Accessible.CheckBox; Accessible.name: title; Accessible.checked: on
        Rectangle { anchors.fill: parent; radius: 16; color: "#ffffff"; opacity: area.containsMouse && tile.usable ? .06 : 0 }
        Icon { id: ic; x: 14; anchors.verticalCenter: parent.verticalCenter; implicitSize: 22; name: tile.icon; dark: tile.on }
        Column {
            anchors { left: ic.right; leftMargin: 11; right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
            Text { width: parent.width; text: tile.title; color: tile.on ? Theme.dark : Theme.ink; font.pixelSize: 13; font.weight: Font.DemiBold; elide: Text.ElideRight; textFormat: Text.PlainText }
            Text { width: parent.width; text: tile.sub; color: tile.on ? "#3b3027" : Theme.dim; font.pixelSize: 11; elide: Text.ElideRight; textFormat: Text.PlainText }
        }
        MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.RightButton; onClicked: e => { if (e.button === Qt.RightButton) tile.more(); else if (tile.usable) tile.toggled() } }
    }
    component Choice: RowLayout {
        property string title; property string key; property var options
        Layout.fillWidth: true; spacing: 6
        Text { text: title; color: Theme.dim; font.pixelSize: 11; Layout.fillWidth: true }
        Repeater { model: options; Chip { required property var modelData; text: modelData[1]; on: Prefs[key] === modelData[0]; onHit: Prefs.set(key, modelData[0]) } }
    }

    MouseArea { anchors.fill: parent; onClicked: Ui.close() }
    Item { id: keys; focus: true; Keys.onEscapePressed: Ui.close() }
    Surface {
        id: box; anchors { right: parent.right; rightMargin: 8 } y: 52; width: 388; height: col.implicitHeight + 44
        opacity: pop.fade; transform: Scale { origin { x: Ui.fromX < 0 ? box.width - 60 : Ui.fromX - box.x; y: 0 } xScale: pop.size; yScale: pop.size }
        MouseArea { anchors.fill: parent }
        ColumnLayout {
            id: col; x: 22; y: 22; width: 344; spacing: 10; Keys.onEscapePressed: Ui.close()
            GridLayout {
                Layout.fillWidth: true; columns: 2; columnSpacing: 10; rowSpacing: 10; uniformCellWidths: true
                Tile { icon: "network-wireless-symbolic"; title: "Wi-Fi"; usable: !!win.wifi && Networking.wifiHardwareEnabled; on: usable && Networking.wifiEnabled
                    sub: !usable ? T.tr("No adapter") : !on ? T.tr("Off") : win.wifi.networks.values.find(n => n.connected)?.name || T.tr("On"); onToggled: Networking.wifiEnabled = !Networking.wifiEnabled; onMore: win.settings("network") }
                Tile { icon: "network-bluetooth-symbolic"; title: "Bluetooth"; usable: !!win.bt; on: win.bt?.enabled ?? false
                    sub: !usable ? T.tr("No adapter") : !on ? T.tr("Off") : win.bt.devices.values.filter(d => d.connected).map(d => d.name).join(", ") || T.tr("On"); onToggled: win.bt.enabled = !win.bt.enabled; onMore: win.settings("bluetooth") }
                Tile { icon: on ? "notification-disabled-symbolic" : "notification-inactive-symbolic"; title: T.tr("Do not disturb"); on: Prefs.quiet; sub: on ? T.tr("On") : T.tr("Off"); onToggled: Prefs.set("quiet", !on) }
                Tile { icon: "redshift-status-on-symbolic"; title: T.tr("Night light"); on: Prefs.night; sub: on ? T.tr("Warmer colours") : T.tr("Off"); onToggled: Prefs.set("night", !on) }
                FocusTile {}
                GameTile {}
            }
            FocusCard { id: time; shown: pop.on; moves: pop.still }
            PhoneTile { id: phone; onHit: Ui.toggle("phone", win.screen, box.x + box.width / 2) }
            RowLayout {
                visible: !!Sound.out; Layout.fillWidth: true; spacing: 8
                Slide { Layout.fillWidth: true; icon: Sound.icon; clickable: true; value: Sound.volume; muted: Sound.muted; onMoved: v => Sound.set(Sound.out, v); onIconClicked: Sound.out.muted = !Sound.out.muted }
                Round {
                    icon: "go-down-symbolic"; rotation: Prefs.mixer ? 180 : 0; tip: activeFocus ? "" : T.tr("Volume of each program"); Behavior on rotation { Glide {} }
                    onHit: Prefs.set("mixer", !Prefs.mixer); activeFocusOnTab: true; border { width: activeFocus ? 2 : 0; color: Theme.ink } Accessible.name: T.tr("Volume of each program"); Accessible.checkable: true; Accessible.checked: Prefs.mixer; Accessible.onPressAction: hit(); Keys.onSpacePressed: hit(); Keys.onReturnPressed: hit()
                }
            }
            SoundMore { Layout.fillWidth: true; shown: pop.on; open: shown && Prefs.mixer && !!Sound.out; most: win.height - 704 - (time.visible ? time.height + 10 : 0) - (phone.visible ? phone.height + 10 : 0); Layout.topMargin: -10 * (1 - part) }
            Slide { Layout.fillWidth: true; visible: !!Sound.mic; icon: muted ? "microphone-sensitivity-muted" : "microphone-sensitivity-high"; clickable: true; value: Sound.mic?.volume ?? 0; muted: Sound.mic?.muted ?? false; onMoved: v => Sound.set(Sound.mic, v); onIconClicked: Sound.mic.muted = !Sound.mic.muted }
            Slide { Layout.fillWidth: true; visible: Screens.kind !== ""; icon: "video-display-brightness"; value: Screens.level; onMoved: v => Screens.set(v) }

            Rectangle {
                visible: !!win.player && win.player.trackTitle !== ""
                Layout.fillWidth: true; Layout.preferredHeight: 64; radius: 16; color: Qt.alpha(Theme.ink, .12)
                Rectangle { id: art; x: 9; anchors.verticalCenter: parent.verticalCenter; width: 46; height: 46; radius: 10; color: Qt.alpha(Theme.ink, .2); clip: true
                    Icon { anchors.centerIn: parent; implicitSize: 26; name: "audio-x-generic"; visible: cover.status !== Image.Ready }
                    Image { id: cover; anchors.fill: parent; source: /^(https:|file:|data:image)/.test(win.player?.trackArtUrl ?? "") ? win.player.trackArtUrl : ""; fillMode: Image.PreserveAspectCrop; asynchronous: true; sourceSize: Qt.size(92, 92) } }
                Column { anchors { left: art.right; leftMargin: 11; right: ctl.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
                    Text { width: parent.width; text: win.player?.trackTitle ?? ""; color: Theme.ink; font.pixelSize: 13; font.weight: Font.DemiBold; elide: Text.ElideRight; textFormat: Text.PlainText }
                    Text { width: parent.width; text: win.player?.trackArtist ?? ""; color: Theme.dim; font.pixelSize: 11; elide: Text.ElideRight; textFormat: Text.PlainText } }
                Row { id: ctl; anchors { right: parent.right; rightMargin: 9; verticalCenter: parent.verticalCenter } spacing: 4
                    Round { width: 30; height: 30; icon: "media-skip-backward-symbolic"; tip: T.tr("Previous"); opacity: win.player?.canGoPrevious ? 1 : .4; onHit: if (win.player?.canGoPrevious) win.player.previous() }
                    Round { width: 30; height: 30; icon: win.player?.isPlaying ? "media-playback-pause-symbolic" : "media-playback-start-symbolic"; tip: T.tr("Play/pause"); onHit: if (win.player?.canTogglePlaying) win.player.togglePlaying() }
                    Round { width: 30; height: 30; icon: "media-skip-forward-symbolic"; tip: T.tr("Next"); opacity: win.player?.canGoNext ? 1 : .4; onHit: if (win.player?.canGoNext) win.player.next() } }
            }

            ColourPicker { Layout.fillWidth: true }
            Choice { title: T.tr("Top bar"); key: "bar"; options: [["full", T.tr("Bar")], ["hidden", T.tr("Hidden")]] }
            Choice { title: T.tr("Weather on the desktop"); key: "weather"; options: [["off", T.tr("Off")], ["snow", T.tr("Snow")], ["rain", T.tr("Rain")]] }
            RowLayout {
                Layout.fillWidth: true; spacing: 8
                Round { icon: "configure-symbolic"; tip: T.tr("Settings"); onHit: win.settings("look") }
                Round { icon: "audio-card"; tip: T.tr("Sound settings"); onHit: win.settings("sound") }
                Text { Layout.fillWidth: true; horizontalAlignment: Text.AlignRight; text: win.sure ? win.sure + "?" : ""; color: Theme.accent; font.pixelSize: 12; font.weight: Font.DemiBold }
                Round { icon: "system-lock-screen-symbolic"; tip: T.tr("Lock"); onHit: Ui.lock() }
                Round { icon: "system-reboot-symbolic"; tip: T.tr("Restart"); armed: win.sure === tip; onHit: win.power(tip, "logoutAndReboot") }
                Round { icon: "system-shutdown-symbolic"; tip: T.tr("Shut down"); armed: win.sure === tip; onHit: win.power(tip, "logoutAndShutdown") }
            }
        }
    }
}
