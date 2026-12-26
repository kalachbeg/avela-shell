import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Notifications
import "I18n.js" as T

PanelWindow {
    id: root
    // one that is closed stays until it has gone: it glides out to the right, then the others close up
    property var cards: []
    readonly property bool away: Ui.popup === "history"
    visible: (cards.length > 0 || Crash.list.length > 0) && (!away || list.opacity > 0)
    WlrLayershell.namespace: "notification"
    readonly property var there: [...list.children.filter(c => c.modelData && !c.leaving && c.fits !== false).map(c => c.face), ...(late.length ? [more] : [])]
    BackgroundEffect.blurRegion: Region { regions: root.away || !Theme.sheer ? [] : areas.instances }
    mask: Region { regions: root.away ? [] : areas.instances }
    Variants { id: areas; model: root.there; Region { required property var modelData; item: modelData; radius: Theme.radius } }
    WlrLayershell.layer: WlrLayer.Overlay
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; right: true }
    margins { top: 34 }
    readonly property int above: 16; readonly property int around: 34      // for the shadows
    implicitWidth: 368 + around; implicitHeight: Math.max(1, tall ? Math.min(tall, room + 40) + above + around : 0)
    readonly property color under: Behind.at(screen, screen.width - 368, 50, 360, Math.min(tall, room + 40))
    // the newest is on top; what does not fit above the dock waits behind "+ 3" and in the calendar's list
    readonly property real room: (screen?.height ?? 1080) - 150
    readonly property var late: list.children.filter(c => c.modelData && !c.leaving && c.fits === false)
    property real tall: 0      // grows at once, shrinks when everything has come to rest
    function fit() { if (list.implicitHeight >= tall) { tall = list.implicitHeight; calm.stop() } else calm.restart() }
    Timer { id: calm; interval: Theme.settle + 50; onTriggered: root.tall = list.implicitHeight }
    color: "transparent"
    function drop(n) { cards = cards.filter(c => c !== n) }
    NotificationServer { id: server; actionsSupported: true; bodySupported: true; imageSupported: true; onNotification: n => { if (Crash.same(n)) return; HistoryLog.add(n); n.tracked = !(Prefs.quiet || Focus.quiet || Game.on) || n.urgency === NotificationUrgency.Critical; if (n.tracked && !root.cards.includes(n)) root.cards = [n, ...root.cards] } }
    Component.onCompleted: cards = server.trackedNotifications.values.slice().reverse()
    Column {
        id: list; x: root.around; y: root.above; width: 360; opacity: root.away ? 0 : 1; Behavior on opacity { Glide { duration: Theme.quick } } onImplicitHeightChanged: root.fit()
        Repeater { model: ScriptModel { values: Crash.list; objectProp: "id" } Item { id: fall; required property var modelData; property Item face: said; width: list.width; implicitHeight: said.height + 8; CrashCard { id: said; behind: root.under; modelData: fall.modelData; width: parent.width } } }
        Repeater {
            model: ScriptModel { values: root.cards }
            Item {
                id: slot
                required property var modelData
                property Item face: card
                property bool leaving: false
                readonly property bool fits: y + card.implicitHeight <= root.room
                opacity: fits ? 1 : 0; Behavior on opacity { Glide { duration: Theme.quick } }
                property real room: 1       // how much of its place it still takes
                width: list.width; implicitHeight: (card.implicitHeight + 8) * room
                RetainableLock { object: slot.modelData; locked: true }
                Connections { target: slot.modelData; function onClosed() { slot.go() } }
                function go() { if (leaving) return; leaving = true; come.stop(); gone.start() }
                Component.onCompleted: { if (Theme.pace > 0) { card.x = width + 8; come.start() } }
                Glide { id: come; target: card; property: "x"; to: 0; duration: Theme.come }
                SequentialAnimation {
                    id: gone; onFinished: root.drop(slot.modelData)
                    ParallelAnimation {
                        NumberAnimation { target: card; property: "x"; to: slot.width + 8; duration: Theme.go; easing.type: Easing.InOutQuad }
                        NumberAnimation { target: card; property: "opacity"; to: 0; duration: Theme.go }
                    }
                    Glide { target: slot; property: "room"; to: 0 }
                }
            Surface {
                id: card; behind: root.under
                readonly property var modelData: slot.modelData
                width: parent.width; implicitHeight: body.implicitHeight + 28
                HoverHandler { id: over }
                Accessible.role: Accessible.Notification; Accessible.name: title.text; Accessible.description: said.text
                // critical ones stay until they are clicked
                Timer { running: !slot.leaving && !over.hovered && !hand.active && card.modelData.urgency !== NotificationUrgency.Critical; interval: card.modelData.expireTimeout > 0 ? card.modelData.expireTimeout : 6000; onTriggered: card.modelData.expire() }
                TapHandler { enabled: !slot.leaving; onTapped: { const a = card.modelData.actions.find(x => x.identifier === "default"); if (a) a.invoke(); else card.modelData.dismiss() } }
                // to the right with the pointer, a finger or the touchpad puts it away
                function loose(speed) { if (slot.leaving) return; if (x > width * .3 || x > 20 && speed > 500) modelData.dismiss(); else come.restart() }
                DragHandler { id: hand; enabled: !slot.leaving; target: card; yAxis.enabled: false; xAxis { minimum: 0; maximum: slot.width + 8 } onActiveChanged: if (active) come.stop(); else card.loose(centroid.velocity.x) }
                WheelHandler {
                    enabled: !slot.leaving; target: null; orientation: Qt.Horizontal; acceptedDevices: PointerDevice.TouchPad | PointerDevice.Mouse
                    onWheel: e => { const d = e.pixelDelta.x || e.angleDelta.x / 2; if (!d) return; come.stop(); card.x = Math.max(0, Math.min(slot.width, card.x + (e.inverted ? d : -d))); idle.restart() }
                }
                Timer { id: idle; interval: 140; onTriggered: card.loose(0) }
                // a file it is about, as Spectacle says after a screenshot: a look at it and the way to its folder
                readonly property string about: { const u = modelData.hints?.["x-kde-urls"]?.[0]; return typeof u === "string" && /^file:\/\/\//.test(u) ? u : "" }
                readonly property bool picture: /\.(png|jpe?g|webp|avif|jxl)$/i.test(about)
                property bool ordinary: false      // a pipe would block every picture after it
                LazyLoader { active: card.picture; Process { running: true; command: ["test", "-f", decodeURIComponent(card.about.slice(7))]; onExited: code => card.ordinary = code === 0 } }
                MouseArea {
                    id: shut; z: 1; anchors { right: parent.right; top: parent.top; margins: 8 } width: 26; height: 26; hoverEnabled: true; enabled: !slot.leaving && slot.fits; onClicked: card.modelData.dismiss()
                    Accessible.role: Accessible.Button; Accessible.name: T.tr("Close") + ": " + title.text; Accessible.onPressAction: card.modelData.dismiss()
                    Rectangle { anchors.fill: parent; radius: 13; color: Theme.ink; opacity: shut.containsMouse ? .12 : 0 }
                    Icon { anchors.centerIn: parent; implicitSize: 14; name: "window-close-symbolic"; opacity: shut.containsMouse ? 1 : over.hovered ? .75 : .4 }
                }
                Icon { id: pic; x: 14; y: 14; implicitSize: 32; name: card.modelData.image || card.modelData.appIcon; fallback: "dialog-information" }
                Column {
                    id: body; anchors { left: pic.right; right: parent.right; top: parent.top; margins: 14 } spacing: 3
                    Text { id: title; width: parent.width - 24; text: HistoryLog.plain(card.modelData.summary.slice(0, 300)); color: Theme.ink; font.pixelSize: 13; font.weight: Font.DemiBold; elide: Text.ElideRight; textFormat: Text.PlainText }
                    Text { id: said; width: parent.width; visible: text !== ""; text: HistoryLog.plain(card.modelData.body.slice(0, 2000)); color: Theme.soft; font.pixelSize: 12; wrapMode: Text.Wrap; maximumLineCount: 4; elide: Text.ElideRight; textFormat: Text.PlainText }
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
    Surface {
        id: more; behind: root.under; visible: root.late.length > 0 && !root.away; width: 360; height: 32; x: root.around; y: root.above + (visible ? Math.min(root.room, ...root.late.map(c => c.y)) : 0); radius: 16
        Text { anchors.centerIn: parent; text: T.tr("%1 more").replace("%1", root.late.length); color: Theme.ink; font.pixelSize: 12 }
        Accessible.role: Accessible.Button; Accessible.name: T.tr("%1 more").replace("%1", root.late.length); Accessible.onPressAction: Ui.toggle("history", root.screen)
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Ui.toggle("history", root.screen) }
    }
}
