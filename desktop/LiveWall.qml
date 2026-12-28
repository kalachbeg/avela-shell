import QtQuick

// What moves above the wallpaper, on one screen. It rests behind windows that hide the wallpaper; then the last picture stays and nothing is drawn.
Item {
    id: wall
    required property Image picture
    required property var screen
    readonly property bool ready: picture.status === Image.Ready
    readonly property bool playing: !Live.resting && !Windows.hidden(screen)
    // behind a game, on a locked screen and with nobody there the video gives its memory back after a while; it starts again from its first picture
    readonly property bool unseen: Ui.locked || Live.alone || Windows.covered(screen)
    property bool dropped: false
    onUnseenChanged: if (!unseen) dropped = false
    Timer { interval: 10000; running: wall.unseen && Live.film; onTriggered: wall.dropped = true }
    Component.onCompleted: Live.player = true
    Loader { anchors.fill: parent; active: wall.ready && Live.scene !== ""; sourceComponent: LiveScene { picture: wall.picture; file: Live.scene; playing: wall.playing } }
    Loader { anchors.fill: parent; active: wall.ready && Live.film && !wall.dropped && (loops || Live.known); property bool loops: /\.webp$/i.test(Live.video); source: !active ? "" : loops ? "LiveLoop.qml" : "LiveVideo.qml"; onLoaded: item.go = Qt.binding(() => wall.playing) }
}
