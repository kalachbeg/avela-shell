import QtQuick
import QtQuick.Layouts
import QtQuick.Window
Flickable {
    id: pg
    default property alias content: inside.data
    clip: true; contentHeight: inside.implicitHeight + 40; boundsBehavior: Flickable.StopAtBounds
    ColumnLayout { id: inside; width: Math.min(pg.width - 48, 680); x: 24; y: 4; spacing: 14 }
    // the keyboard may walk to something further down
    readonly property Item focused: Window.activeFocusItem
    onFocusedChanged: {
        let p = focused; while (p && p !== contentItem) p = p.parent
        if (!p) return
        const y = focused.mapToItem(contentItem, 0, 0).y
        if (y < contentY + 10) contentY = Math.max(0, y - 40); else if (y + focused.height > contentY + height - 10) contentY = Math.min(contentHeight - height, y + focused.height - height + 40)
    }
}
