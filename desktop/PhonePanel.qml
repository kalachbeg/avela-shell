import QtQuick
import QtQuick.Layouts
import QtQuick.Window
import Quickshell
import Quickshell.Wayland
import "I18n.js" as T

// Behind the tile of the control panel: what your phone can do from here.
PanelWindow {
    id: win
    Pop { id: pop; win: win; name: "phone"; onOpened: { win.answer = ""; if (win.d) Phone.at = win.d.id; list.contentY = 0; keys.forceActiveFocus() } }
    visible: pop.there
    WlrLayershell.namespace: "utility"
    BackgroundEffect.blurRegion: Region { item: pop.still ? box : null; radius: Theme.radius }
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: pop.on ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    mask: pop.mask
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"

    readonly property var d: Phone.phone
    readonly property bool near: d?.near ?? false
    readonly property var music: d?.music ?? null
    property string answer: ""      // the message that is being answered
    function can(what) { return near && d.can.includes(what) }
    function ask(what, more) { if (d) Phone.ask(what, d.id, more) }
    function back() { Ui.toggle("control", Ui.screen) }
    onDChanged: if (!d && pop.on) back()      // it was unpaired meanwhile

    component Deed: Rectangle {
        id: deed
        property string icon; property string title; property string plug; property string said
        signal hit()
        readonly property bool usable: win.can(plug)
        readonly property bool did: Phone.told(win.d?.id ?? "", said)
        function press() { if (usable) hit() }
        Layout.fillWidth: true; Layout.preferredHeight: 58; radius: 16; opacity: usable ? 1 : .45; color: did ? Theme.fill : Qt.alpha(Theme.ink, .12); border { width: activeFocus ? 2 : 0; color: Theme.ink }
        Behavior on color { Tint {} }
        activeFocusOnTab: usable; Accessible.role: Accessible.Button; Accessible.name: title; Accessible.focusable: usable; Accessible.onPressAction: press()
        Keys.onSpacePressed: press(); Keys.onReturnPressed: press(); Keys.onEnterPressed: press()
        Rectangle { anchors.fill: parent; radius: 16; color: "#ffffff"; opacity: over.containsMouse && deed.usable ? .06 : 0 }
        Icon { id: ic; x: 14; anchors.verticalCenter: parent.verticalCenter; implicitSize: 22; name: deed.did ? "checkmark-symbolic" : deed.icon; dark: deed.did }
        Text { anchors { left: ic.right; leftMargin: 11; right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter } text: deed.title; color: deed.did ? Theme.dark : Theme.ink; font.pixelSize: 13; font.weight: Font.DemiBold; wrapMode: Text.Wrap; maximumLineCount: 2; elide: Text.ElideRight }
        MouseArea { id: over; anchors.fill: parent; hoverEnabled: true; onClicked: deed.press() }
    }

    // the small buttons, reached with the Tab key too
    component Ball: Round { activeFocusOnTab: true; Accessible.focusable: true; Accessible.onPressAction: hit(); border { width: activeFocus ? 2 : 0; color: Theme.ink } Keys.onSpacePressed: hit(); Keys.onReturnPressed: hit(); Keys.onEnterPressed: hit() }
    component Word: Chip { activeFocusOnTab: true; Accessible.focusable: true; Accessible.onPressAction: if (!on) hit(); border { width: activeFocus ? 2 : 0; color: Theme.ink } Keys.onSpacePressed: if (!on) hit(); Keys.onReturnPressed: if (!on) hit(); Keys.onEnterPressed: if (!on) hit() }

    MouseArea { anchors.fill: parent; onClicked: Ui.close() }
    Item { id: keys; focus: true; Keys.onEscapePressed: Ui.close(); Keys.onLeftPressed: win.back() }
    Surface {
        id: box
        anchors { right: parent.right; rightMargin: 8 } y: 52; width: 388; height: col.implicitHeight + 44
        opacity: pop.fade; transform: Scale { origin { x: Ui.fromX < 0 ? box.width / 2 : Ui.fromX - box.x; y: 0 } xScale: pop.size; yScale: pop.size }
        MouseArea { anchors.fill: parent }
        ColumnLayout {
            id: col; x: 22; y: 22; width: 344; spacing: 10
            RowLayout {
                spacing: 11
                Ball { icon: "go-previous-symbolic"; tip: T.tr("Back"); onHit: win.back() }
                Column {
                    Layout.fillWidth: true
                    Text { width: parent.width; text: win.d?.name ?? ""; color: Theme.ink; font.pixelSize: 15; font.weight: Font.DemiBold; elide: Text.ElideRight; textFormat: Text.PlainText; Accessible.role: Accessible.Heading; Accessible.name: text }
                    Text { width: parent.width; text: !win.near ? T.tr("Out of reach") : win.d.charging ? T.tr("Charging") : T.tr("Connected"); color: Theme.dim; font.pixelSize: 11; elide: Text.ElideRight }
                }
                PhoneCharge { d: win.d }
            }
            Flow {
                visible: Phone.mine.length > 1; Layout.fillWidth: true; spacing: 6
                Repeater { model: Phone.mine; Word { required property var modelData; text: modelData.name.length > 22 ? modelData.name.slice(0, 21) + "…" : modelData.name; on: modelData.id === win.d?.id; onHit: { win.answer = ""; Phone.at = modelData.id } } }
            }
            SetEmpty { visible: !win.near; icon: "smartphone"; title: T.tr("Out of reach"); text: T.tr("Turn on the phone, open KDE Connect on it and stay on the same network.") }
            GridLayout {
                visible: win.near; Layout.fillWidth: true; columns: 2; columnSpacing: 10; rowSpacing: 10; uniformCellWidths: true
                Deed { icon: "call-incoming-symbolic"; title: T.tr("Ring my phone"); plug: "findmyphone"; said: "ring"; onHit: win.ask("ring") }
                Deed { icon: "document-send-symbolic"; title: T.tr("Send files"); plug: "share"; said: "sent"; onHit: { win.ask("choose", { title: T.tr("Send files") }); Ui.close() } }
                Deed { icon: "edit-paste-symbolic"; title: T.tr("Send the clipboard"); plug: "clipboard"; said: "clipboard"; onHit: win.ask("clipboard") }
                Deed { icon: "folder-symbolic"; title: T.tr("Open its files"); plug: "sftp"; said: "browse"; onHit: { win.ask("browse"); Ui.close() } }
            }
            SetNote { text: Phone.told(win.d?.id ?? "", "failed") ? T.tr("That did not work. Is the phone still near?") : "" }

            Rectangle {
                visible: win.near && !!win.music && win.music.title !== ""
                Layout.fillWidth: true; Layout.preferredHeight: 64; radius: 16; color: Qt.alpha(Theme.ink, .12)
                Rectangle { id: art; x: 9; anchors.verticalCenter: parent.verticalCenter; width: 46; height: 46; radius: 10; color: Qt.alpha(Theme.ink, .2); Icon { anchors.centerIn: parent; implicitSize: 26; name: "audio-x-generic" } }
                Column { anchors { left: art.right; leftMargin: 11; right: ctl.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
                    Text { width: parent.width; text: win.music?.title ?? ""; color: Theme.ink; font.pixelSize: 13; font.weight: Font.DemiBold; elide: Text.ElideRight; textFormat: Text.PlainText }
                    Text { width: parent.width; text: win.music?.artist || win.music?.player || ""; color: Theme.dim; font.pixelSize: 11; elide: Text.ElideRight; textFormat: Text.PlainText } }
                Row { id: ctl; anchors { right: parent.right; rightMargin: 9; verticalCenter: parent.verticalCenter } spacing: 4
                    Ball { width: 30; height: 30; icon: "media-skip-backward-symbolic"; tip: T.tr("Previous"); onHit: win.ask("music", { act: "Previous" }) }
                    Ball { width: 30; height: 30; icon: win.music?.playing ? "media-playback-pause-symbolic" : "media-playback-start-symbolic"; tip: T.tr("Play/pause"); onHit: win.ask("music", { act: "PlayPause" }) }
                    Ball { width: 30; height: 30; icon: "media-skip-forward-symbolic"; tip: T.tr("Next"); onHit: win.ask("music", { act: "Next" }) } }
            }
            Flow {
                visible: win.near && (win.music?.players.length ?? 0) > 1; Layout.fillWidth: true; spacing: 6
                Repeater { model: win.music?.players.slice(0, 4) ?? []; Word { required property string modelData; text: modelData.length > 22 ? modelData.slice(0, 21) + "…" : modelData; on: win.music?.player === modelData; onHit: win.ask("player", { name: modelData }) } }
            }

            RowLayout {
                visible: win.can("notifications"); Layout.topMargin: 4
                Text { Layout.fillWidth: true; text: win.d?.notes.length ? T.tr("Notifications") : T.tr("No notifications"); color: win.d?.notes.length ? Theme.ink : Theme.soft; font.pixelSize: 13; font.weight: win.d?.notes.length ? Font.DemiBold : Font.Normal }
                Word { visible: win.d?.notes.some(n => n.close) ?? false; text: T.tr("Clear all"); onHit: win.ask("clear") }
            }
            ListView {
                id: list
                visible: win.can("notifications") && count > 0; Layout.fillWidth: true; Layout.preferredHeight: Math.min(contentHeight, Math.max(150, win.height - 560)); clip: true; spacing: 6; boundsBehavior: Flickable.StopAtBounds
                model: ScriptModel { values: win.d?.notes ?? []; objectProp: "note" }
                delegate: Rectangle {
                    id: card
                    required property var modelData
                    required property int index
                    readonly property bool open: win.answer === modelData.note
                    function reply() { win.answer = modelData.note; field.input.forceActiveFocus() }
                    function send() { if (field.text.trim()) { win.ask("reply", { note: modelData.note, text: field.text }); field.text = ""; win.answer = ""; keys.forceActiveFocus() } }
                    function drop() { if (modelData.close) { win.ask("dismiss", { note: modelData.note }); keys.forceActiveFocus() } }
                    width: list.width; height: body.implicitHeight + 22; radius: 12; color: Qt.alpha(Theme.ink, over.hovered ? .11 : .07); border { width: activeFocus ? 2 : 0; color: Theme.ink }
                    activeFocusOnTab: true; onActiveFocusChanged: if (activeFocus) list.positionViewAtIndex(index, ListView.Contain)
                    Accessible.role: Accessible.ListItem; Accessible.name: [modelData.app, modelData.title, modelData.text].filter(t => t).join(", "); Accessible.focusable: true
                    Keys.onDeletePressed: drop(); Keys.onReturnPressed: if (modelData.reply) reply()
                    HoverHandler { id: over }
                    Column {
                        id: body; x: 14; y: 11; width: parent.width - 28; spacing: 3
                        Text { width: parent.width - 26; text: card.modelData.app; color: Theme.dim; font.pixelSize: 11; elide: Text.ElideRight; textFormat: Text.PlainText }
                        Text { width: parent.width; visible: text !== ""; text: card.modelData.title; color: Theme.ink; font.pixelSize: 13; font.weight: Font.DemiBold; elide: Text.ElideRight; textFormat: Text.PlainText }
                        Text { width: parent.width; visible: text !== ""; text: card.modelData.text; color: Theme.soft; font.pixelSize: 12; wrapMode: Text.Wrap; maximumLineCount: 4; elide: Text.ElideRight; textFormat: Text.PlainText }
                        Item { width: 1; height: 3; visible: card.modelData.reply }
                        Word { visible: card.modelData.reply && !card.open; text: T.tr("Reply"); onHit: card.reply() }
                        RowLayout {
                            visible: card.open; width: parent.width; spacing: 6
                            SetField { id: field; Layout.fillWidth: true; hint: T.tr("Write a reply"); input.maximumLength: 4000; onAccepted: card.send(); input.Keys.onEscapePressed: { win.answer = ""; keys.forceActiveFocus() } }
                            Ball { icon: "document-send-symbolic"; tip: T.tr("Send"); onHit: card.send() }
                        }
                    }
                    MouseArea {
                        id: x; visible: card.modelData.close; anchors { right: parent.right; top: parent.top; margins: 6 } width: 26; height: 26; hoverEnabled: true; onClicked: card.drop()
                        Accessible.role: Accessible.Button; Accessible.name: T.tr("Remove") + ": " + card.modelData.title; Accessible.onPressAction: card.drop()
                        Rectangle { anchors.fill: parent; radius: 13; color: Theme.ink; opacity: x.containsMouse ? .12 : 0 }
                        Icon { anchors.centerIn: parent; implicitSize: 14; name: "window-close-symbolic"; opacity: x.containsMouse ? 1 : over.hovered ? .75 : .4 }
                    }
                }
            }
        }
    }
}
