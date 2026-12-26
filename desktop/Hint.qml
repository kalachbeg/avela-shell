import QtQuick
import Quickshell
import Quickshell.Wayland
import "I18n.js" as T

// Short signs from KDE's services: the keyboard's language, the touchpad, Wi-Fi, power. Volume and brightness have VolumeHint.
PanelWindow {
    id: win
    property string icon
    property string text
    property real part: -1      // 0 to 1: a bar as well
    visible: false
    WlrLayershell.namespace: "on-screen-display"
    BackgroundEffect.blurRegion: Region { item: Theme.sheer ? face : null; radius: Theme.radius }
    WlrLayershell.layer: WlrLayer.Overlay
    exclusionMode: ExclusionMode.Ignore
    anchors.bottom: true
    margins.bottom: 84 - room
    readonly property int room: 34      // for the shadow
    implicitWidth: Math.max(part < 0 ? 0 : 260, Math.min(520, Math.ceil(label.implicitWidth) + 68)) + 2 * room; implicitHeight: 48 + 2 * room
    color: "transparent"
    mask: Region {}
    function show(icon, text, part) { win.icon = icon; win.text = text; win.part = part ?? -1; if (Ui.locked) return; screen = Windows.screen ?? Quickshell.screens[0]; visible = true; hide.restart() }
    readonly property var signs: ({
        touchpadEnabledChanged: ["input-touchpad", T.tr("Touchpad")], wifiEnabledChanged: ["network-wireless", "Wi-Fi"], bluetoothEnabledChanged: ["preferences-system-bluetooth", "Bluetooth"],
        wwanEnabledChanged: ["network-mobile", T.tr("Mobile data")], virtualKeyboardEnabledChanged: ["input-keyboard", T.tr("Screen keyboard")]
    })
    Connections {
        target: Hotkeys
        function onOsd(what, a) {
            if (win.signs[what]) win.show(win.signs[what][0], win.signs[what][1] + ": " + T.tr(a[0] ? "On" : "Off"))
            else if (what === "kbdLayoutChanged") win.show("input-keyboard", a[0])
            else if (what === "showText") win.show(a[0], a[1])
            else if (what === "keyboardBrightnessChanged") win.show("input-keyboard", T.tr("Keyboard light"), a[0] / 100)
            else if (what === "mediaPlayerVolumeChanged") win.show(a[2], a[1], a[0] / 100)
            else if (what === "powerProfileChanged") win.show("battery-profile-" + ({ "power-saver": "powersave", performance: "performance" }[a[0]] ?? "balanced"), T.tr({ "power-saver": "Power saving", performance: "Performance" }[a[0]] ?? "Balanced"))
            else if (what === "powerManagementInhibitedChanged") win.show("system-suspend", T.tr(a[0] ? "The computer stays awake" : "The computer may sleep again"))
            else if (what === "hide") win.visible = false
        }
    }
    Connections { target: Charge; function onLow(d) { win.show(d.icon, d.title + ": " + d.charge + "%", d.charge / 100) } }
    Timer { id: hide; interval: 1600; onTriggered: win.visible = false }
    Surface {
        id: face; anchors { fill: parent; margins: win.room }
        behind: Behind.at(win.screen, (win.screen.width - width) / 2, win.screen.height - 132, width, 48)
        Icon { id: ic; x: 16; anchors.verticalCenter: parent.verticalCenter; implicitSize: 20; name: win.icon; fallback: "dialog-information" }
        Text { id: label; anchors { left: ic.right; leftMargin: 14; right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter; verticalCenterOffset: win.part < 0 ? 0 : -7 } text: win.text; color: Theme.ink; font.pixelSize: 13; font.weight: Font.DemiBold; elide: Text.ElideRight; textFormat: Text.PlainText }
        Rectangle { visible: win.part >= 0; anchors { left: label.left; right: label.right; top: label.bottom; topMargin: 5 } height: 5; radius: 2.5; color: Qt.alpha(Theme.ink, .15)
            Rectangle { height: 5; radius: 2.5; width: parent.width * Math.max(0, Math.min(1, win.part)); color: Theme.fill; Behavior on width { enabled: win.backingWindowVisible; Glide { duration: Theme.quick } } } }
    }
}
