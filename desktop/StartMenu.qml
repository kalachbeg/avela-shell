import QtQuick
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
    onVisibleChanged: if (visible) { field.text = ""; grid.currentIndex = 0; grid.positionViewAtBeginning(); field.forceActiveFocus() }

    readonly property var all: DesktopEntries.applications.values.filter(a => !a.noDisplay).sort((a, b) => a.name.localeCompare(b.name))
    readonly property string query: field.text.trim().toLocaleLowerCase()
    readonly property var shown: {
        if (!query) return [...all.filter(a => Pins.ids.includes(a.id)), ...all.filter(a => !Pins.ids.includes(a.id))]
        const rank = a => { const n = a.name.toLocaleLowerCase(); return n.startsWith(query) ? 0 : n.includes(query) ? 1 : (a.genericName + " " + a.keywords.join(" ")).toLocaleLowerCase().includes(query) ? 2 : 3 }
        return all.map(a => [rank(a), a]).filter(x => x[0] < 3).sort((x, y) => x[0] - y[0]).map(x => x[1])
    }
    function run(a) { if (!a) return; Ui.close(); a.execute() }

    MouseArea { anchors.fill: parent; onClicked: Ui.close() }      // a click outside closes it
    Rectangle {
        x: 8; y: 50; width: 600; height: Math.min(640, menu.height - 120); radius: 20; color: Theme.surface
        MouseArea { anchors.fill: parent }
        Rectangle {
            id: bar; anchors { left: parent.left; right: parent.right; top: parent.top; margins: 14 } height: 46; radius: 23; color: Qt.alpha(Theme.ink, .12)
            Icon { x: 16; anchors.verticalCenter: parent.verticalCenter; implicitSize: 18; name: "search-symbolic" }
            TextInput {
                id: field; anchors { left: parent.left; right: parent.right; leftMargin: 46; rightMargin: 20; verticalCenter: parent.verticalCenter }
                color: Theme.ink; font.pixelSize: 15; clip: true; selectByMouse: true; focus: true
                onTextChanged: grid.currentIndex = 0
                Text { visible: !field.text; text: T.tr("Search applications, files and settings"); color: Theme.soft; font: field.font }
                Keys.onEscapePressed: { if (text) text = ""; else Ui.close() }
                Keys.onDownPressed: grid.moveCurrentIndexDown()
                Keys.onUpPressed: grid.moveCurrentIndexUp()
                Keys.onTabPressed: grid.moveCurrentIndexRight()
                Keys.onReturnPressed: menu.run(menu.shown[grid.currentIndex])
                Keys.onEnterPressed: menu.run(menu.shown[grid.currentIndex])
            }
        }
        GridView {
            id: grid; anchors { left: parent.left; right: parent.right; top: bar.bottom; bottom: parent.bottom; margins: 14 }
            cellWidth: Math.floor(width / 6); cellHeight: 92; clip: true; boundsBehavior: Flickable.StopAtBounds; model: menu.shown
            delegate: MouseArea {
                id: tile
                required property var modelData
                required property int index
                width: grid.cellWidth; height: grid.cellHeight; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: e => { if (e.button === Qt.RightButton) Pins.toggle(modelData.id); else menu.run(modelData) }
                Rectangle { anchors.fill: parent; anchors.margins: 3; radius: 14; color: Qt.alpha(Theme.ink, tile.GridView.isCurrentItem ? .16 : tile.containsMouse ? .09 : 0) }
                Icon { id: ic; anchors.horizontalCenter: parent.horizontalCenter; y: 13; implicitSize: 42; name: tile.modelData.icon }
                Rectangle { visible: Pins.ids.includes(tile.modelData.id); x: parent.width - 18; y: 11; width: 6; height: 6; radius: 3; color: Theme.accent }
                Text { anchors { top: ic.bottom; topMargin: 7; left: parent.left; right: parent.right; margins: 4 } text: tile.modelData.name; color: Theme.ink; font.pixelSize: 12; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; textFormat: Text.PlainText }
            }
        }
        Text { anchors.centerIn: grid; visible: grid.count === 0; text: T.tr("No results"); color: Theme.soft; font.pixelSize: 14 }
    }
}
