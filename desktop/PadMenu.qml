import QtQuick
import "I18n.js" as T

// The menu of a right click, in the look of the tray menus. entries: [{ text, icon, run, sure }], null is a line; sure: asks for a second click.
MouseArea {
    id: menu
    property var entries: []
    property var drawn: []       // still there while it fades away, but no longer to be clicked
    property int at: -1
    property int asked: -1       // was clicked once
    property bool above: false   // stands on the lower edge, its middle at spot.x
    readonly property bool open: entries.length > 0
    property point spot
    property alias face: box
    property bool blurred: false      // what is behind it is blurred, so that it may be glass
    anchors.fill: parent; visible: open || box.opacity > 0; enabled: open; acceptedButtons: Qt.LeftButton | Qt.RightButton; hoverEnabled: true
    onPressed: shut()
    onWheel: shut()
    function show(p, list, byKey) { spot = p; asked = -1; drawn = entries = list; at = byKey ? 0 : -1 }
    function shut() { entries = [] }
    function run(i) { const e = entries[i]; if (!e) return; if (e.sure && asked !== i) { asked = i; return } shut(); e.run() }
    function key(e) {
        const step = d => { let i = at < 0 && d < 0 ? 0 : at; do i = (i + d + entries.length) % entries.length; while (!entries[i]); at = i }
        if (e.key === Qt.Key_Escape || e.key === Qt.Key_Menu) shut()
        else if (e.key === Qt.Key_Down || e.key === Qt.Key_Tab) step(1)
        else if (e.key === Qt.Key_Up || e.key === Qt.Key_Backtab) step(-1)
        else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) run(at)
    }
    Surface {
        id: box
        x: Math.max(8, Math.min(menu.width - width - 8, menu.spot.x - (menu.above ? width / 2 : 0))); y: Math.max(8, menu.above ? menu.height - height - 8 : Math.min(menu.height - height - 8, menu.spot.y))
        width: { let w = 178; for (let i = 0; i < list.count; i++) w = Math.max(w, list.itemAt(i)?.implicitWidth ?? 0); return Math.min(360, w + 12) }
        height: rows.implicitHeight + 12; blurred: menu.blurred
        Behavior on color { Tint {} }
        Accessible.role: Accessible.PopupMenu; Accessible.name: T.tr("Menu")
        opacity: menu.open ? 1 : 0; transform: Scale { origin { x: menu.spot.x - box.x; y: menu.above ? box.height : menu.spot.y - box.y } xScale: box.size; yScale: box.size }
        property real size: menu.open ? 1 : .92
        Behavior on opacity { Glide { duration: Theme.quick } }
        Behavior on size { Glide {} }
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.LeftButton | Qt.RightButton }
        Column {
            id: rows; x: 6; y: 6; width: parent.width - 12
            Repeater {
                id: list; model: menu.drawn
                MouseArea {
                    id: row
                    required property var modelData
                    required property int index
                    width: rows.width; height: modelData ? 34 : 11; implicitWidth: modelData ? label.x + label.implicitWidth + 16 : 0; hoverEnabled: true; enabled: !!modelData
                    onEntered: menu.at = index; onClicked: menu.run(index)
                    Accessible.ignored: !modelData; Accessible.role: Accessible.MenuItem; Accessible.name: modelData?.text ?? ""; Accessible.onPressAction: menu.run(index)
                    Rectangle { visible: !row.modelData; anchors { left: parent.left; right: parent.right; leftMargin: 10; rightMargin: 10; verticalCenter: parent.verticalCenter } height: 1; color: Theme.line }
                    Rectangle { anchors.fill: parent; radius: 10; color: Theme.ink; opacity: row.modelData && menu.at === row.index ? .12 : 0; Behavior on opacity { Glide { duration: Theme.quick } } }
                    Icon { visible: !!row.modelData?.icon; x: 11; anchors.verticalCenter: parent.verticalCenter; implicitSize: 16; name: row.modelData?.icon ?? ""; opacity: .85 }
                    Text { id: label; x: 38; width: row.width - x - 10; anchors.verticalCenter: parent.verticalCenter; text: menu.asked === row.index ? T.tr("Click again") : row.modelData?.text ?? ""; color: Theme.ink; font.pixelSize: 13; elide: Text.ElideRight; textFormat: Text.PlainText }
                }
            }
        }
    }
}
