import QtQuick
// The background of everything Avela draws: what it is made of is chosen in the settings, see Material.qml.
Rectangle {
    id: face
    property point place: Qt.point(0, 0)      // on the screen, when the grain has to run on into something beside it
    radius: Theme.radius; color: Theme.surface; border { width: 1; color: Theme.edge }
    Grain { anchors { fill: parent; margins: 1 } radius: face.radius - 1; place: Qt.point(face.place.x + 1, face.place.y + 1) }
}
