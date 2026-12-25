import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Notifications
import "I18n.js" as T

PanelWindow {
    id: root
    visible: (server.trackedNotifications.values.length > 0 || Crash.list.length > 0) && Ui.popup !== "history"
    WlrLayershell.namespace: "notification"
    BackgroundEffect.blurRegion: Region { regions: Theme.sheer ? cards.instances : [] }
    Variants { id: cards; model: list.children.filter(c => c.modelData); Region { required property var modelData; item: modelData; radius: Theme.radius } }
    WlrLayershell.layer: WlrLayer.Overlay
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; right: true }
    margins { top: 50; right: 8 }
    implicitWidth: 360; implicitHeight: Math.max(1, list.implicitHeight)
    color: "transparent"
    NotificationServer { id: server; actionsSupported: true; bodySupported: true; imageSupported: true; onNotification: n => { if (Crash.same(n)) return; HistoryLog.add(n); n.tracked = !(Prefs.quiet || Focus.quiet || Game.on) || n.urgency === NotificationUrgency.Critical } }
    Column {
        id: list; width: parent.width; spacing: 8
        Repeater { model: ScriptModel { values: Crash.list; objectProp: "id" } CrashCard { width: list.width } }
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
                // a file it is about, as Spectacle says after a screenshot: a look at it and the way to its folder
                readonly property string about: { const u = modelData.hints?.["x-kde-urls"]?.[0]; return typeof u === "string" && /^file:\/\/\//.test(u) ? u : "" }
                readonly property bool picture: /\.(png|jpe?g|webp|avif|jxl)$/i.test(about)
                property bool ordinary: false      // a pipe would block every picture after it
                LazyLoader { active: card.picture; Process { running: true; command: ["test", "-f", decodeURIComponent(card.about.slice(7))]; onExited: code => card.ordinary = code === 0 } }
                Icon { id: pic; x: 14; y: 14; implicitSize: 32; name: card.modelData.image || card.modelData.appIcon; fallback: "dialog-information" }
                Column {
                    id: body; anchors { left: pic.right; right: parent.right; top: parent.top; margins: 14 } spacing: 3
                    Text { width: parent.width; text: card.modelData.summary.slice(0, 300); color: Theme.ink; font.pixelSize: 13; font.weight: Font.DemiBold; elide: Text.ElideRight; textFormat: Text.PlainText }
                    Text { width: parent.width; visible: text !== ""; text: card.modelData.body.slice(0, 2000); color: Theme.soft; font.pixelSize: 12; wrapMode: Text.Wrap; maximumLineCount: 4; elide: Text.ElideRight; textFormat: Text.PlainText }
                    Item { width: parent.width; height: visible ? view.height + 8 : 0; visible: view.status === Image.Ready
                        Image { id: view; y: 6; width: parent.width; height: Math.min(150, implicitWidth > 0 ? width * implicitHeight / implicitWidth : 0); fillMode: Image.PreserveAspectFit; horizontalAlignment: Image.AlignLeft; asynchronous: true; cache: false; mipmap: true; sourceSize: Qt.size(640, 0); source: card.ordinary ? card.about : "" } }
                    Row { spacing: 6; topPadding: 4; visible: acts.count > 0 || card.about !== ""
                        Rectangle { visible: card.about !== ""; width: folder.implicitWidth + 22; height: 26; radius: 13; color: Qt.alpha(Theme.ink, .12)
                            Text { id: folder; anchors.centerIn: parent; text: T.tr("Open folder"); color: Theme.ink; font.pixelSize: 11 }
                            MouseArea { anchors.fill: parent; onClicked: { Quickshell.execDetached(["busctl", "--user", "call", "org.freedesktop.FileManager1", "/org/freedesktop/FileManager1", "org.freedesktop.FileManager1", "ShowItems", "ass", "1", card.about, ""]); card.modelData.dismiss() } } }
                        Repeater { id: acts; model: card.modelData.actions.filter(a => a.identifier !== "default")
                            Rectangle { id: act; required property var modelData; width: lbl.implicitWidth + 22; height: 26; radius: 13; color: Qt.alpha(Theme.ink, .12)
                                Text { id: lbl; anchors.centerIn: parent; text: act.modelData.text; color: Theme.ink; font.pixelSize: 11; textFormat: Text.PlainText }
                                MouseArea { anchors.fill: parent; onClicked: act.modelData.invoke() } } } }
                }
            }
        }
    }
}
