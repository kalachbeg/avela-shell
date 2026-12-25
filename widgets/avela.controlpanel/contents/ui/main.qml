import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.plasma.private.volume as Vol
import org.kde.bluezqt as BluezQt
import org.kde.plasma.networkmanagement as Net
import "I18n.js" as T

PlasmoidItem {
    id: root
    toolTipMainText: T.tr("Control panel")
    toolTipSubText: (sink ? T.tr("Sound") + " " + pct(sink) + "%" : "") + (btOn ? " · Bluetooth" : "")
    readonly property color fg: Kirigami.Theme.textColor
    readonly property var sink: Vol.PreferredDevice.sink
    function pct(o) { return o ? Math.round(o.volume / Vol.PulseAudio.NormalVolume * 100) : 0 }
    function setVol(o, f) { if (!o) return; o.volume = Math.round(Math.max(0, Math.min(1, f)) * Vol.PulseAudio.NormalVolume); if (f > 0 && o.muted) o.muted = false }
    readonly property string volIcon: !sink || sink.muted || pct(sink) === 0 ? "audio-volume-muted" : pct(sink) < 34 ? "audio-volume-low" : pct(sink) < 67 ? "audio-volume-medium" : "audio-volume-high"
    readonly property bool btOn: BluezQt.Manager.bluetoothOperational
    Net.ConnectionIcon { id: netIcon }

    compactRepresentation: MouseArea {
        id: cbtn
        property int wheelSum: 0
        Layout.minimumWidth: icons.implicitWidth + 16; Layout.maximumWidth: Layout.minimumWidth
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton
        onClicked: e => { if (e.button === Qt.MiddleButton) { if (root.sink) root.sink.muted = !root.sink.muted } else root.expanded = !root.expanded }
        onWheel: e => { wheelSum += e.angleDelta.y; while (Math.abs(wheelSum) >= 120) { const s = wheelSum > 0 ? 1 : -1; root.setVol(root.sink, (root.pct(root.sink) + 5 * s) / 100); wheelSum -= 120 * s } }
        Rectangle { anchors.fill: parent; anchors.topMargin: 5; anchors.bottomMargin: 5; radius: height / 2; color: root.fg; opacity: root.expanded ? .16 : cbtn.containsMouse ? .09 : 0; Behavior on opacity { NumberAnimation { duration: 120 } } }
        Row {
            id: icons; anchors.centerIn: parent; spacing: 9
            Repeater {
                model: [netIcon.connectionIcon || "network-wired-disconnected", root.btOn ? "network-bluetooth" : "bluetooth-disabled", root.volIcon]
                Kirigami.Icon { required property string modelData; width: 18; height: 18; source: modelData; anchors.verticalCenter: parent?.verticalCenter }
            }
        }
    }

    fullRepresentation: Item {
        Layout.preferredWidth: 372; Layout.minimumWidth: 372; Layout.maximumWidth: 372
        Layout.preferredHeight: panel.implicitHeight + 28; Layout.minimumHeight: Layout.preferredHeight; Layout.maximumHeight: Layout.preferredHeight
        ControlPanel { id: panel; x: 14; y: 14; width: 344; active: root.expanded; onDone: root.expanded = false }
    }
}
