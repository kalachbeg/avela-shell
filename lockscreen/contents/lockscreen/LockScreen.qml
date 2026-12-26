import QtQuick

// kscreenlocker_greet loads this file once for every screen, covers everything and checks the password; the screen opens only when it says so.
// Kept as small as possible: when Avela's face cannot be loaded, Plasma's own takes its place, and when even this file is broken, KDE's plain one.
Item {
    id: root
    // these names belong to KDE; its own face looks for "root" too
    property bool debug: false
    property string notification
    property bool viewVisible: false
    signal clearPassword()
    signal notificationRepeated()

    implicitWidth: 800; implicitHeight: 600
    Loader {
        id: face
        anchors.fill: parent; focus: true
        source: "AvelaLock.qml"
        onStatusChanged: if (status === Loader.Error && source.toString().endsWith("AvelaLock.qml")) Qt.callLater(() => face.source = "file:///usr/share/plasma/shells/org.kde.plasma.desktop/contents/lockscreen/LockScreenUi.qml")
    }
}
