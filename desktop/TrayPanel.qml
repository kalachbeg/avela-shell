import QtQuick
import QtQuick.Layouts
import Quickshell

// One level of a tray menu. A submenu is another one of these beside it.
Item {
    id: panel
    property var handle: null
    property string name
    property var parentPanel: null
    property var sub: next.item       // the open submenu
    readonly property var panes: sub ? [sub, ...sub.panes] : []      // it and what came out of it
    property int at: -1               // the row the keys are on
    property int opened: -1           // the row whose submenu is open
    readonly property real maxHeight: (Window.height || 800) - 112
    width: Math.max(180, Math.min(340, rows.implicitWidth + 12)); height: Math.min(maxHeight, rows.implicitHeight + 12)
    visible: list.count > 0
    Accessible.role: Accessible.PopupMenu; Accessible.name: name

    function shut() { opened = -1; next.setSource("") }
    function open(i, byKey) {
        const r = list.itemAt(i); if (!r || opened === i) return
        shut(); opened = i
        next.setSource("TrayPanel.qml", { handle: r.modelData, name: r.modelData.text, parentPanel: panel, at: byKey ? 0 : -1 })
    }
    function run(i, byKey) {
        const e = list.itemAt(i)?.modelData; if (!e || e.isSeparator || !e.enabled) return
        if (e.hasChildren) open(i, byKey); else { e.triggered(); Ui.close() }
    }
    function step(d) {
        const n = list.count; let i = at < 0 && d < 0 ? n : at
        for (let k = 0; k < n; k++) { i = (i + d + n) % n; const e = list.itemAt(i).modelData; if (!e.isSeparator && e.enabled) { at = i; show(i); return } }
    }
    function show(i) { const r = list.itemAt(i); flick.contentY = Math.max(0, Math.min(Math.max(flick.contentY, r.y + r.height - flick.height), r.y)) }
    function key(e) {
        if (e.key === Qt.Key_Down || e.key === Qt.Key_Tab) step(1)
        else if (e.key === Qt.Key_Up || e.key === Qt.Key_Backtab) step(-1)
        else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) run(at, true)
        else if (e.key === Qt.Key_Right) { if (list.itemAt(at)?.modelData.hasChildren) run(at, true) }
        else if ((e.key === Qt.Key_Left || e.key === Qt.Key_Escape) && parentPanel) parentPanel.shut()
    }

    Surface { anchors.fill: parent; visible: !!panel.parentPanel }      // the first level hangs from the bar, see TrayMenu.qml
    QsMenuOpener { id: opener; menu: panel.handle }
    MouseArea { anchors.fill: parent; acceptedButtons: Qt.LeftButton | Qt.RightButton }
    Flickable {
        id: flick; anchors { fill: parent; margins: 6 } contentHeight: rows.implicitHeight; clip: true; boundsBehavior: Flickable.StopAtBounds
        ColumnLayout {
            id: rows; width: flick.width; spacing: 0
            // room for signs only when some entry has one
            readonly property bool signs: { for (const e of opener.children?.values ?? []) if (e.icon || e.buttonType !== QsMenuButtonType.None) return true; return false }
            Repeater {
                id: list; model: opener.children
                MouseArea {
                    id: row
                    required property var modelData
                    required property int index
                    readonly property bool line: modelData.isSeparator
                    readonly property bool usable: !line && modelData.enabled
                    readonly property bool checkable: modelData.buttonType !== QsMenuButtonType.None
                    readonly property bool lit: usable && (containsMouse || panel.at === index || panel.opened === index)
                    Layout.fillWidth: true; Layout.preferredHeight: line ? 11 : 32
                    implicitWidth: line ? 0 : label.x + label.implicitWidth + (modelData.hasChildren ? 38 : 14)
                    hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onEntered: { if (!usable) return; panel.at = index; if (panel.opened !== index) wait.restart() }
                    onExited: wait.stop()
                    onClicked: panel.run(index, false)
                    Timer { id: wait; interval: 160; onTriggered: if (row.modelData.hasChildren) panel.open(row.index, false); else panel.shut() }
                    Accessible.ignored: line
                    Accessible.role: checkable ? Accessible.CheckBox : Accessible.MenuItem; Accessible.name: modelData.text; Accessible.checkable: checkable; Accessible.checked: sign.on; Accessible.onPressAction: panel.run(index, true)
                    Rectangle { visible: row.line; anchors { left: parent.left; right: parent.right; leftMargin: 10; rightMargin: 10; verticalCenter: parent.verticalCenter } height: 1; color: Theme.line }
                    Rectangle { visible: !row.line; anchors.fill: parent; radius: 10; color: Theme.ink; opacity: row.lit ? .12 : 0; Behavior on opacity { Glide { duration: Theme.quick } } }
                    Item {
                        id: sign; x: 10; width: 18; height: 18; anchors.verticalCenter: parent.verticalCenter; visible: !row.line; opacity: row.usable ? 1 : .4
                        readonly property bool on: row.modelData.checkState === Qt.Checked
                        Icon { anchors.fill: parent; visible: !row.checkable && row.modelData.icon !== ""; name: row.modelData.icon }
                        Rectangle {
                            visible: row.checkable; anchors.centerIn: parent; width: 16; height: 16; radius: row.modelData.buttonType === QsMenuButtonType.RadioButton ? 8 : 5
                            color: sign.on ? Theme.fill : Qt.alpha(Theme.ink, .12)
                            Rectangle { visible: sign.on && parent.radius === 8; anchors.centerIn: parent; width: 6; height: 6; radius: 3; color: Theme.dark }
                            Icon { visible: sign.on && parent.radius !== 8; anchors.centerIn: parent; implicitSize: 12; name: "checkmark-symbolic"; dark: true }
                            Rectangle { visible: row.modelData.checkState === Qt.PartiallyChecked; anchors.centerIn: parent; width: 8; height: 2; radius: 1; color: Theme.ink }
                        }
                    }
                    Text { id: label; visible: !row.line; x: rows.signs ? 38 : 12; width: row.width - x - (row.modelData.hasChildren ? 34 : 10); anchors.verticalCenter: parent.verticalCenter; text: row.modelData.text; color: Theme.ink; opacity: row.usable ? 1 : .4; font.pixelSize: 13; elide: Text.ElideRight; textFormat: Text.PlainText }
                    Icon { visible: !row.line && row.modelData.hasChildren; anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter } implicitSize: 16; name: "go-next-symbolic"; opacity: row.usable ? .75 : .3 }
                }
            }
        }
    }
    Loader {
        id: next
        opacity: 0; onLoaded: { opacity = 0; unfold.restart() } Glide { id: unfold; target: next; property: "opacity"; from: 0; to: 1; duration: Theme.quick }
        // to the right when there is room, otherwise to the left
        readonly property real w: item?.width ?? 0
        x: { panel.x; panel.width; const l = panel.mapToItem(null, 0, 0).x; return l + panel.width + 4 + w + 8 <= (panel.Window.width || 9999) ? panel.width + 4 : -w - 4 }
        y: { const r = list.itemAt(panel.opened); if (!r) return 0; panel.y; const top = panel.mapToItem(null, 0, 0).y, want = r.y + 6 - flick.contentY - 6; return Math.min(want, (panel.Window.height || 9999) - 60 - top - (item?.height ?? 0)) }
    }
}
