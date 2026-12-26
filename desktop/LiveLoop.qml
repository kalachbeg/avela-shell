import QtQuick

// An animated WebP: the video player does not know them.
AnimatedImage {
    property bool go: false
    id: loop
    source: Picture.link(Live.video); fillMode: Image.PreserveAspectCrop; asynchronous: true; cache: false; paused: !go
}
