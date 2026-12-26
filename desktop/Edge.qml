import QtQuick

// The background of a bar. Where a panel hangs from it (Joined.qml) its line is open, from "from" to "to"; at the ends of the bar the side then runs on straight.
Surface {
    id: bar
    property real from: 0
    property real to: 0
    readonly property bool open: to > from
    rim { gapFrom: open ? from : 0; gapTo: open ? to : 0 }
    bottomLeftRadius: open ? Math.max(0, Math.min(radius, from)) : radius
    bottomRightRadius: open ? Math.max(0, Math.min(radius, width - to)) : radius
}
