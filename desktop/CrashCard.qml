import QtQuick
import Quickshell
import "I18n.js" as T

// A program closed by itself: what it was, a way back to it, and what happened when you ask.
Surface {
    id: card
    required property var modelData
    property bool more: false
    implicitHeight: body.implicitHeight + 28; Accessible.role: Accessible.AlertMessage; Accessible.name: Crash.title(modelData)
    HoverHandler { id: over }
    Timer { running: !over.hovered && !card.more; interval: 20000; onTriggered: Crash.close(card.modelData.id) }
    TapHandler { onTapped: Crash.close(card.modelData.id) }
    component Act: Rectangle {
        id: act; property string text; property bool main: false; signal hit()
        width: lbl.implicitWidth + 22; height: 26; radius: 13; color: main ? Theme.fill : Qt.alpha(Theme.ink, .12); Accessible.role: Accessible.Button; Accessible.name: text; Accessible.onPressAction: hit()
        Text { id: lbl; anchors.centerIn: parent; text: act.text; color: act.main ? Theme.dark : Theme.ink; font.pixelSize: 11 }
        MouseArea { anchors.fill: parent; onClicked: act.hit() }
    }
    Icon { id: pic; x: 14; y: 14; implicitSize: 32; name: card.modelData.icon }
    Column {
        id: body; anchors { left: pic.right; right: parent.right; top: parent.top; margins: 14 } spacing: 3
        Text { width: parent.width; text: Crash.title(card.modelData); color: Theme.ink; font.pixelSize: 13; font.weight: Font.DemiBold; wrapMode: Text.Wrap; maximumLineCount: 2; elide: Text.ElideRight; textFormat: Text.PlainText }
        Text { width: parent.width; text: T.tr(card.more ? card.modelData.why : card.modelData.again ? "An update or a restart of the computer may help." : "You can simply open it again."); color: Theme.soft; font.pixelSize: 12; wrapMode: Text.Wrap; textFormat: Text.PlainText }
        Row { spacing: 6; topPadding: 4
            Act { main: true; text: T.tr("Open again"); onHit: Crash.open(card.modelData.id) }
            Act { visible: !card.more; text: T.tr("What happened"); onHit: card.more = true }
            Act { id: copy; property bool did: false; visible: card.more; text: did ? T.tr("Copied") : T.tr("Copy details"); onHit: { Quickshell.clipboardText = card.modelData.details; did = true; back.restart() }
                Timer { id: back; interval: 1800; onTriggered: copy.did = false } } }
    }
}
