import QtQuick

// The background of a bar. Where a panel hangs from it (Joined.qml) its line is open, from "from" to "to"; at the ends of the bar the side then runs on straight.
Item {
    id: bar
    property real from: 0
    property real to: 0
    property bool up: false      // the panel stands above it
    property point place       // on the screen, as in Surface.qml
    readonly property bool open: to > from
    Surface { anchors.fill: parent; visible: !bar.open; place: bar.place }
    Loader {
        anchors.fill: parent; active: bar.open
        sourceComponent: Item {
            component Piece: Item {
                property bool cut: false
                height: bar.height; clip: true
                Surface { place: Qt.point(bar.place.x, bar.place.y + y); x: -parent.x; y: parent.cut && bar.up ? -40 : 0; width: bar.width; height: bar.height + (parent.cut ? 40 : 0) }
            }
            Piece { width: Math.max(0, Math.round(bar.from)) }
            Piece { cut: true; x: Math.max(0, Math.round(bar.from)); width: Math.min(bar.width, Math.round(bar.to)) - x }
            Piece { x: Math.min(bar.width, Math.round(bar.to)); width: bar.width - x }
        }
    }
}
