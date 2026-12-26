import QtQuick
// The background of everything Avela draws: what it is made of is chosen in the settings, see Material.qml.
Rectangle {
    id: face
    property color behind: Theme.material.worst      // what shows through, see Behind.qml
    property bool blurred: true      // before the blur is there it is not see-through
    property point place: Qt.point(0, 0)      // on the screen, when the grain has to run on into something beside it
    property alias rim: light
    radius: Theme.radius; color: blurred ? Theme.glass(behind) : Qt.alpha(Theme.base, 1)
    Rim { id: light }
    Grain { anchors { fill: parent; margins: 1 } radius: Math.max(0, face.radius - 1); place: Qt.point(face.place.x + 1, face.place.y + 1) }
}
