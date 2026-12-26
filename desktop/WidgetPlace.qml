import QtQuick
// Where something that is carried would stand, with a line when that is the middle of the screen.
Item {
    id: it
    property bool on: false
    property rect place
    anchors.fill: parent; visible: on
    component Line: Rectangle { color: Qt.alpha(Theme.accent, .8) }
    Line { visible: Math.abs(it.place.x + it.place.width / 2 - it.width / 2) < 1; x: Math.round(it.width / 2); width: 1; height: it.height }
    Line { visible: Math.abs(it.place.y + it.place.height / 2 - it.height / 2) < 1; y: Math.round(it.height / 2); height: 1; width: it.width }
    Rectangle {
        x: it.place.x; y: it.place.y; width: it.place.width; height: it.place.height; radius: Theme.radius + 6; color: Qt.alpha(Theme.accent, .16); border { width: 2; color: Qt.alpha(Theme.accent, .8) }
        Behavior on x { enabled: it.on; Glide { duration: Theme.quick } }
        Behavior on y { enabled: it.on; Glide { duration: Theme.quick } }
    }
}
