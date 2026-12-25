import QtQuick
import QtQuick.Layouts
import QtQuick.Window
Item {
    id: pg
    default property alias content: inside.data
    property var head: null
    property alias view: view
    property real bottomMargin: 0
    readonly property real wide: inside.width
    // brings something on the page into sight
    function show(item, soft) {
        const y = item.mapToItem(view.contentItem, 0, 0).y, most = Math.max(0, view.contentHeight + view.bottomMargin - view.height)
        const to = Math.max(0, Math.min(most, y - Math.max(20, Math.min(view.height * .3, (view.height - item.height) / 2))))
        glide.stop(); if (soft) { glide.to = to; glide.start() } else view.contentY = to
    }
    Flickable {
        id: view; anchors.fill: parent; bottomMargin: pg.bottomMargin
        clip: true; contentHeight: inside.implicitHeight + 52; boundsBehavior: Flickable.StopAtBounds
        NumberAnimation { id: glide; target: view; property: "contentY"; duration: 240; easing.type: Easing.OutCubic }
        ColumnLayout {
            id: inside; width: Math.min(pg.width - 48, 780 + Math.max(0, pg.width - 1100) * .4); x: Math.round((pg.width - width) / 2); y: 22; spacing: 14
            SetHead { page: pg.head }
        }
    }
    SetScroll { view: view }
    // the keyboard may walk to something further down
    readonly property Item focused: Window.activeFocusItem
    onFocusedChanged: {
        let p = focused; while (p && p !== view.contentItem) p = p.parent
        if (!p) return
        const y = focused.mapToItem(view.contentItem, 0, 0).y
        if (y < view.contentY + 10 || y + focused.height > view.contentY + view.height - pg.bottomMargin - 10) show(focused, true)
    }
}
