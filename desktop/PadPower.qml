import QtQuick
import QtQuick.Effects
import Quickshell
import "I18n.js" as T

// Who is logged in, and the ways to leave. The first click asks, the second one does it.
Glass {
    id: bar
    property string sure: ""
    signal done()       // give the keyboard back
    onSureChanged: if (sure) wait.restart()
    Timer { id: wait; interval: 5000; onTriggered: bar.sure = "" }
    radius: height / 2; width: row.width + 16; height: 52; shadow: false; tint: Qt.alpha(Theme.base, .5)
    MouseArea { anchors.fill: parent }
    Row {
        id: row; anchors.centerIn: parent; spacing: 6
        Rectangle {
            width: 36; height: 36; radius: 18; color: Theme.fill; border { width: Theme.glassy ? 1 : 0; color: Theme.shine }
            Text { anchors.centerIn: parent; visible: photo.status !== Image.Ready; text: who.name.charAt(0).toUpperCase(); color: Theme.dark; font.pixelSize: 15; font.weight: Font.DemiBold }
            Image { id: photo; anchors.fill: parent; visible: false; source: Login.avatar === "" ? "" : Login.avatar[0] === "/" ? "file://" + Login.avatar : Login.avatar; asynchronous: true; sourceSize: Qt.size(72, 72); fillMode: Image.PreserveAspectCrop; layer.enabled: true }
            Rectangle { id: round; anchors.fill: parent; radius: 18; visible: false; layer.enabled: true }
            MultiEffect { anchors.fill: parent; visible: photo.status === Image.Ready; source: photo; maskEnabled: true; maskSource: round; maskThresholdMin: .5; maskSpreadAtMin: 1 }
        }
        Text {
            id: who; readonly property string name: Login.fullName || Quickshell.env("USER") || ""
            leftPadding: 6; rightPadding: 16; width: Math.max(150, Math.min(240, implicitWidth)); anchors.verticalCenter: parent.verticalCenter; elide: Text.ElideRight; textFormat: Text.PlainText
            text: bar.sure ? bar.sure + "?" : name; color: bar.sure ? Theme.accent : Theme.ink; font.pixelSize: 14; font.weight: Font.DemiBold
            Accessible.role: Accessible.StaticText; Accessible.name: text
        }
        Repeater {
            model: [["system-lock-screen-symbolic", T.tr("Lock"), () => Ui.lock(), true], ["system-log-out-symbolic", T.tr("Log out"), () => Windows.leave()], ["system-suspend-symbolic", T.tr("Sleep"), () => Quickshell.execDetached(["systemctl", "suspend"])],
                    ["system-reboot-symbolic", T.tr("Restart"), () => Windows.leave("logoutAndReboot")], ["system-shutdown-symbolic", T.tr("Shut down"), () => Windows.leave("logoutAndShutdown")]]
            Round {
                required property var modelData
                icon: modelData[0]; tip: modelData[1]; armed: bar.sure === tip; activeFocusOnTab: true; Accessible.focusable: true; Accessible.onPressAction: hit()
                Behavior on color { Tint {} }
                Keys.onReturnPressed: hit(); Keys.onEnterPressed: hit(); Keys.onSpacePressed: hit(); Keys.onEscapePressed: { bar.sure = ""; bar.done() }
                onHit: { if (modelData[3] || armed) { bar.sure = ""; Ui.close(); modelData[2]() } else bar.sure = tip }
                Rectangle { anchors { fill: parent; margins: -3 } radius: height / 2; color: "transparent"; border { width: 1; color: Theme.accent } visible: parent.activeFocus }
            }
        }
    }
}
