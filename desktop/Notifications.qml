import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications

PanelWindow {
    id: root
    visible: server.trackedNotifications.values.length > 0 && Ui.popup !== "history"
    WlrLayershell.namespace: "notification"
    BackgroundEffect.blurRegion: Region { regions: cards.instances }
    Variants { id: cards; model: list.children.filter(c => c.modelData); Region { required property var modelData; item: modelData; radius: Theme.radius } }
    WlrLayershell.layer: WlrLayer.Overlay
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; right: true }
    margins { top: 50; right: 8 }
    implicitWidth: 360; implicitHeight: Math.max(1, list.implicitHeight)
    color: "transparent"
    NotificationServer { id: server; actionsSupported: true; bodySupported: true; imageSupported: true; onNotification: n => { HistoryLog.add(n); n.tracked = !(Prefs.quiet || Focus.quiet || Game.on) || n.urgency === NotificationUrgency.Critical } }
    Column {
        id: list; width: parent.width; spacing: 8
        Repeater {
            model: server.trackedNotifications
            Surface {
                id: card
                required property var modelData
                width: list.width; implicitHeight: body.implicitHeight + 28
                HoverHandler { id: over }
                // critical ones stay until they are clicked
                Timer { running: !over.hovered && card.modelData.urgency !== NotificationUrgency.Critical; interval: card.modelData.expireTimeout > 0 ? card.modelData.expireTimeout : 6000; onTriggered: card.modelData.expire() }
                TapHandler { onTapped: { const a = card.modelData.actions.find(x => x.identifier === "default"); if (a) a.invoke(); else card.modelData.dismiss() } }
                Icon { id: pic; x: 14; y: 14; implicitSize: 32; name: card.modelData.image || card.modelData.appIcon; fallback: "dialog-information" }
                Column {
                    id: body; anchors { left: pic.right; right: parent.right; top: parent.top; margins: 14 } spacing: 3
                    Text { width: parent.width; text: card.modelData.summary.slice(0, 300); color: Theme.ink; font.pixelSize: 13; font.weight: Font.DemiBold; elide: Text.ElideRight; textFormat: Text.PlainText }
                    Text { width: parent.width; visible: text !== ""; text: card.modelData.body.slice(0, 2000); color: Theme.soft; font.pixelSize: 12; wrapMode: Text.Wrap; maximumLineCount: 4; elide: Text.ElideRight; textFormat: Text.PlainText }
                    Row { spacing: 6; topPadding: 4; visible: acts.count > 0
                        Repeater { id: acts; model: card.modelData.actions.filter(a => a.identifier !== "default")
                            Rectangle { id: act; required property var modelData; width: lbl.implicitWidth + 22; height: 26; radius: 13; color: Qt.alpha(Theme.ink, .12)
                                Text { id: lbl; anchors.centerIn: parent; text: act.modelData.text; color: Theme.ink; font.pixelSize: 11; textFormat: Text.PlainText }
                                MouseArea { anchors.fill: parent; onClicked: act.modelData.invoke() } } } }
                }
            }
        }
    }
}
