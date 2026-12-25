import QtQuick
import Quickshell
import Quickshell.Wayland
import "I18n.js" as T

// Every program, full screen, a page at a time.
PanelWindow {
    id: win
    visible: Ui.popup === "launchpad"
    screen: Ui.screen ?? Quickshell.screens[0]
    WlrLayershell.namespace: "avela-launchpad"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: "#99191817"
    onVisibleChanged: if (visible) { field.text = ""; at = 0; pages.positionViewAtBeginning(); pages.currentIndex = 0; field.forceActiveFocus() }

    readonly property int per: 35      // 7 x 5
    readonly property bool searching: field.text.trim() !== ""
    readonly property var shown: searching ? Search.find(field.text) : Search.all
    readonly property var split: { const p = []; for (let i = 0; i < shown.length; i += per) p.push(shown.slice(i, i + per)); return p }
    property int at: 0      // the program Enter starts while searching
    function run(a) { if (!a) return; Ui.close(); a.execute() }

    MouseArea {
        anchors.fill: parent; onClicked: Ui.close()
        property int sum: 0
        onWheel: e => { sum += e.angleDelta.y || e.angleDelta.x; if (Math.abs(sum) >= 120) { if (sum > 0) pages.decrementCurrentIndex(); else pages.incrementCurrentIndex(); sum = 0 } }
    }
    Rectangle {
        id: box; anchors.horizontalCenter: parent.horizontalCenter; y: 64; width: 340; height: 42; radius: 21; color: "#24f3ece4"; border { width: 1; color: Qt.alpha(Theme.accent, .4) }
        Icon { x: 15; anchors.verticalCenter: parent.verticalCenter; implicitSize: 18; name: "search-symbolic" }
        TextInput {
            id: field; anchors { left: parent.left; right: parent.right; leftMargin: 43; rightMargin: 18; verticalCenter: parent.verticalCenter }
            color: "#f7f1ea"; font.pixelSize: 15; clip: true; focus: true; selectionColor: Theme.accent
            onTextChanged: { win.at = 0; pages.currentIndex = 0 }
            Text { visible: !field.text; text: T.tr("Search"); color: "#b9a792"; font: field.font }
            Keys.onPressed: e => {
                const move = d => { win.at = Math.max(0, Math.min(win.shown.length - 1, win.at + d)); pages.currentIndex = Math.floor(win.at / win.per) }
                let ok = true
                if (e.key === Qt.Key_Escape) { if (text) text = ""; else Ui.close() }
                else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) { if (win.searching) win.run(win.shown[win.at]) }
                else if (e.key === Qt.Key_Right) { if (win.searching) move(1); else pages.incrementCurrentIndex() }
                else if (e.key === Qt.Key_Left) { if (win.searching) move(-1); else pages.decrementCurrentIndex() }
                else if (e.key === Qt.Key_Down && win.searching) move(7)
                else if (e.key === Qt.Key_Up && win.searching) move(-7)
                else ok = false
                e.accepted = ok
            }
        }
    }
    ListView {
        id: pages; anchors { horizontalCenter: parent.horizontalCenter; top: box.bottom; bottom: dots.top; topMargin: 34; bottomMargin: 16 }
        width: Math.min(parent.width - 80, 1260); orientation: ListView.Horizontal; snapMode: ListView.SnapOneItem; highlightRangeMode: ListView.StrictlyEnforceRange; highlightMoveDuration: 260; clip: true
        model: win.split
        delegate: Item {
            id: page
            required property var modelData
            required property int index
            width: pages.width; height: pages.height
            Grid {
                columns: 7
                Repeater {
                    model: page.modelData
                    MouseArea {
                        id: app
                        required property var modelData
                        required property int index
                        readonly property int ic: Math.max(32, Math.min(72, height - 36))
                        width: Math.floor(page.width / 7); height: Math.floor(page.height / 5); hoverEnabled: true
                        onClicked: win.run(modelData)
                        Rectangle { anchors.centerIn: parent; width: Math.min(parent.width - 12, 150); height: Math.min(parent.height - 6, 138); radius: 22; color: "#f3ece4"; opacity: win.searching && page.index * win.per + app.index === win.at ? .18 : app.containsMouse ? .10 : 0; Behavior on opacity { NumberAnimation { duration: 120 } } }
                        Column {
                            anchors.centerIn: parent; spacing: app.ic < 72 ? 6 : 10; width: Math.min(parent.width - 24, 138)
                            Icon { anchors.horizontalCenter: parent.horizontalCenter; implicitSize: app.ic; name: app.modelData.icon; scale: app.pressed ? .92 : 1 }
                            Text { width: parent.width; text: app.modelData.name; textFormat: Text.PlainText; color: "#f7f1ea"; font.pixelSize: 14; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight }
                        }
                    }
                }
            }
        }
    }
    Row {
        id: dots; anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 76 } spacing: 10; opacity: win.split.length > 1 ? 1 : 0
        Repeater { model: win.split.length; Rectangle { required property int index; width: 8; height: 8; radius: 4; color: index === pages.currentIndex ? Theme.accent : Qt.alpha(Theme.ink, .35); MouseArea { anchors.fill: parent; anchors.margins: -5; onClicked: pages.currentIndex = parent.index } } }
    }
}
