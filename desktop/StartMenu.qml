import QtQuick
import QtQuick.Controls as QQC
import Quickshell
import Quickshell.Wayland
import "I18n.js" as T

PanelWindow {
    id: menu
    visible: Ui.popup === "start"
    screen: Ui.screen ?? Quickshell.screens[0]
    WlrLayershell.namespace: "avela-start"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    onVisibleChanged: if (visible) { field.text = ""; sure = ""; apps.positionViewAtBeginning(); favs.currentIndex = 0; apps.currentIndex = 0; field.forceActiveFocus() }

    readonly property var pins: Pins.ids.map(id => Search.all.find(a => a.id === id)).filter(a => a)
    readonly property bool searching: field.text.trim() !== ""
    readonly property var hits: Search.find(field.text)
    property string sure: ""      // power button that waits for a second click
    function run(a) { if (!a) return; Ui.close(); a.execute() }
    function type(e) { if (e.text && e.text >= " " && e.text !== "\x7f" && !(e.modifiers & Qt.ControlModifier)) { field.text += e.text; field.forceActiveFocus(); e.accepted = true } }

    component Head: Text { color: Theme.soft; font.pixelSize: 12; font.weight: Font.DemiBold }
    component Tile: MouseArea {
        id: tile
        required property var modelData
        readonly property bool here: GridView.isCurrentItem && GridView.view.activeFocus
        width: GridView.view.cellWidth; height: GridView.view.cellHeight; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: e => { if (e.button === Qt.RightButton) Pins.toggle(modelData.id); else menu.run(modelData) }
        Rectangle { anchors.fill: parent; anchors.margins: 3; radius: 14; color: Theme.ink; opacity: tile.here ? .16 : tile.containsMouse ? .09 : 0; Behavior on opacity { NumberAnimation { duration: 120 } } }
        Icon { id: ic; anchors.horizontalCenter: parent.horizontalCenter; y: 13; implicitSize: 42; name: tile.modelData.icon; scale: tile.pressed ? .92 : 1; Behavior on scale { NumberAnimation { duration: 90 } } }
        Text { anchors { top: ic.bottom; topMargin: 7; left: parent.left; right: parent.right; margins: 2 } text: tile.modelData.name; color: Theme.ink; font.pixelSize: 12; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; textFormat: Text.PlainText }
    }

    MouseArea { anchors.fill: parent; onClicked: Ui.close() }      // a click outside closes it
    Surface {
        x: 8; y: 52; width: 616; height: Math.min(657, menu.height - 112)
        MouseArea { anchors.fill: parent }
        Rectangle {
            id: bar; anchors { left: parent.left; right: parent.right; top: parent.top; margins: 22 } height: 46; radius: 23
            color: Qt.alpha(Theme.ink, .12); border { width: 1; color: field.activeFocus ? Qt.alpha(Theme.accent, .5) : "transparent" }
            Icon { x: 17; anchors.verticalCenter: parent.verticalCenter; implicitSize: 18; name: "search-symbolic" }
            TextInput {
                id: field; anchors { left: parent.left; right: parent.right; leftMargin: 46; rightMargin: 20; verticalCenter: parent.verticalCenter }
                color: Theme.ink; font.pixelSize: 15; clip: true; selectByMouse: true; selectionColor: Theme.accent; focus: true
                onTextChanged: list.currentIndex = 0
                Text { visible: !field.text; text: T.tr("Search applications, files and settings"); color: Theme.soft; font: field.font }
                Keys.onPressed: e => {
                    let ok = true
                    if (e.key === Qt.Key_Escape) { if (text) text = ""; else Ui.close() }
                    else if (e.key === Qt.Key_Down) { if (menu.searching) list.incrementCurrentIndex(); else favs.forceActiveFocus() }
                    else if (e.key === Qt.Key_Up && menu.searching) list.decrementCurrentIndex()
                    else if ((e.key === Qt.Key_Return || e.key === Qt.Key_Enter) && menu.searching) menu.run(menu.hits[Math.max(0, list.currentIndex)])
                    else ok = false
                    e.accepted = ok
                }
            }
        }
        Item {
            id: main; visible: !menu.searching
            anchors { left: parent.left; right: parent.right; top: bar.bottom; bottom: foot.top; leftMargin: 22; rightMargin: 22; topMargin: 16; bottomMargin: 6 }
            Head { id: h1; x: 8; text: T.tr("Pinned") }
            GridView {
                id: favs; anchors { left: parent.left; right: parent.right; top: h1.bottom; topMargin: 6 } height: Math.min(2, Math.max(1, Math.ceil(count / 6))) * cellHeight
                cellWidth: Math.floor(width / 6); cellHeight: 92; clip: true; interactive: count > 12; model: menu.pins; delegate: Tile {}
                Keys.onReturnPressed: menu.run(menu.pins[currentIndex]); Keys.onEscapePressed: Ui.close()
                Keys.onUpPressed: { if (currentIndex < 6) field.forceActiveFocus(); else moveCurrentIndexUp() }
                Keys.onDownPressed: { if (currentIndex + 6 >= count) apps.forceActiveFocus(); else moveCurrentIndexDown() }
                Keys.onPressed: e => menu.type(e)
            }
            Head { id: h2; x: 8; anchors.top: favs.bottom; anchors.topMargin: 14; text: T.tr("All applications") }
            GridView {
                id: apps; anchors { left: parent.left; right: parent.right; top: h2.bottom; bottom: parent.bottom; topMargin: 6 }
                cellWidth: Math.floor(width / 6); cellHeight: 92; clip: true; model: Search.all; delegate: Tile {} boundsBehavior: Flickable.StopAtBounds
                Keys.onReturnPressed: menu.run(Search.all[currentIndex]); Keys.onEscapePressed: Ui.close()
                Keys.onUpPressed: { if (currentIndex < 6) favs.forceActiveFocus(); else moveCurrentIndexUp() }
                Keys.onPressed: e => menu.type(e)
            }
        }
        ListView {
            id: list; anchors.fill: main; visible: menu.searching; model: menu.hits; clip: true; spacing: 2; boundsBehavior: Flickable.StopAtBounds; highlightMoveDuration: 0
            delegate: MouseArea {
                id: hit; required property var modelData
                width: ListView.view.width; height: 54; hoverEnabled: true; onClicked: menu.run(modelData)
                Rectangle { anchors.fill: parent; radius: 14; color: Theme.ink; opacity: hit.ListView.isCurrentItem ? .14 : hit.containsMouse ? .08 : 0 }
                Icon { id: hi; x: 12; anchors.verticalCenter: parent.verticalCenter; implicitSize: 34; name: hit.modelData.icon }
                Column { anchors { left: hi.right; right: parent.right; leftMargin: 14; rightMargin: 14; verticalCenter: parent.verticalCenter }
                    Text { width: parent.width; text: hit.modelData.name; color: Theme.ink; font.pixelSize: 14; elide: Text.ElideRight; textFormat: Text.PlainText }
                    Text { width: parent.width; visible: text !== ""; text: hit.modelData.comment || hit.modelData.genericName; color: Theme.soft; font.pixelSize: 11; elide: Text.ElideRight; textFormat: Text.PlainText } }
            }
        }
        Text { anchors.centerIn: main; visible: menu.searching && list.count === 0; text: T.tr("No results"); color: Theme.soft; font.pixelSize: 14 }
        Item {
            id: foot; anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: 30; rightMargin: 22; bottomMargin: 16 } height: 46
            Rectangle { anchors { left: parent.left; right: parent.right; top: parent.top; rightMargin: 8 } height: 1; color: Theme.line }
            Text { y: 18; text: menu.sure ? menu.sure + "?" : Quickshell.env("USER"); color: menu.sure ? Theme.accent : Theme.ink; font.pixelSize: 13; font.weight: Font.DemiBold }
            Row {
                anchors { right: parent.right; bottom: parent.bottom } spacing: 2
                Repeater {      // the first click asks, the second one does it
                    model: [["system-lock-screen-symbolic", T.tr("Lock"), () => Ui.lock(), true], ["system-log-out-symbolic", T.tr("Log out"), () => Windows.leave()], ["system-suspend-symbolic", T.tr("Sleep"), () => Quickshell.execDetached(["systemctl", "suspend"])],
                            ["system-reboot-symbolic", T.tr("Restart"), () => Quickshell.execDetached(["systemctl", "reboot"])], ["system-shutdown-symbolic", T.tr("Shut down"), () => Quickshell.execDetached(["systemctl", "poweroff"])]]
                    MouseArea {
                        id: pw; required property var modelData
                        width: 36; height: 34; hoverEnabled: true
                        onClicked: { if (modelData[3] || menu.sure === modelData[1]) { Ui.close(); modelData[2]() } else menu.sure = modelData[1] }
                        Rectangle { anchors.fill: parent; radius: 12; color: Theme.ink; opacity: menu.sure === pw.modelData[1] ? .2 : pw.containsMouse ? .12 : 0 }
                        Icon { anchors.centerIn: parent; implicitSize: 18; name: pw.modelData[0]; opacity: pw.containsMouse ? 1 : .75 }
                        QQC.ToolTip { visible: pw.containsMouse; delay: 500; text: pw.modelData[1] }
                    }
                }
            }
        }
    }
}
