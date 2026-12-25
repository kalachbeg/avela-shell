import QtQuick

// What moves above the wallpaper, on one screen. It rests behind a window that fills the screen; then the last picture stays and nothing is drawn.
Item {
    id: wall
    required property Image picture
    required property var screen
    readonly property bool ready: picture.status === Image.Ready
    readonly property bool playing: !Live.resting && !Windows.filled(screen)
    Loader { anchors.fill: parent; active: wall.ready && Live.scene !== ""; sourceComponent: LiveScene { picture: wall.picture; file: Live.scene; playing: wall.playing } }
    Loader { anchors.fill: parent; active: wall.ready && Live.film; source: !active ? "" : /\.webp$/i.test(Live.video) ? "LiveLoop.qml" : "LiveVideo.qml"; onLoaded: item.go = Qt.binding(() => wall.playing) }
}
