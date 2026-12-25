import QtQuick
// A thin bar beside a list or page: where you are in it, and a way to pull it along.
Item {
    id: bar
    property Flickable view
    readonly property real room: Math.max(1, view.contentHeight + view.topMargin + view.bottomMargin - view.height)
    readonly property real start: view.originY - view.topMargin
    anchors { top: view.top; bottom: view.bottom; right: view.right; margins: 3 } width: 10; visible: room > 2
    Rectangle {
        id: thumb; anchors.right: parent.right; width: area.containsMouse || area.pressed ? 6 : 3; radius: width / 2; color: Theme.ink; opacity: area.containsMouse || area.pressed ? .5 : bar.view.moving ? .4 : .18
        height: Math.max(36, bar.height * bar.height / (bar.height + bar.room)); y: (bar.height - height) * Math.max(0, Math.min(1, (bar.view.contentY - bar.start) / bar.room))
        Behavior on opacity { NumberAnimation { duration: 200 } } Behavior on width { NumberAnimation { duration: 120 } }
    }
    MouseArea {
        id: area; anchors.fill: parent; hoverEnabled: true; preventStealing: true
        property real grab: 0
        function to(y) { bar.view.contentY = bar.start + bar.room * Math.max(0, Math.min(1, (y - grab) / (bar.height - thumb.height))) }
        onPressed: e => { grab = e.y >= thumb.y && e.y <= thumb.y + thumb.height ? e.y - thumb.y : thumb.height / 2; to(e.y) }
        onPositionChanged: e => { if (pressed) to(e.y) }
    }
}
