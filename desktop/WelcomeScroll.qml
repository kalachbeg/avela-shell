import QtQuick
import QtQuick.Window

// A step that is higher than the assistant: it scrolls, and the keyboard brings what it reaches into sight.
Item {
    id: f
    default property alias content: view.flickableData
    property alias tall: view.contentHeight
    Flickable { id: view; anchors.fill: parent; clip: true; boundsBehavior: Flickable.StopAtBounds; Glide { id: glide; target: view; property: "contentY" } }
    SetScroll { view: view; anchors.rightMargin: -14 }
    readonly property Item focused: Window.activeFocusItem
    onFocusedChanged: {
        let p = focused; while (p && p !== view.contentItem) p = p.parent
        if (!p) return
        const y = focused.mapToItem(view.contentItem, 0, 0).y, to = y < view.contentY + 34 ? y - 34 : Math.max(view.contentY, y + focused.height + 8 - view.height)      // with the heading above it
        glide.to = Math.max(0, Math.min(tall - view.height, to)); if (glide.to !== view.contentY) glide.restart()
    }
}
