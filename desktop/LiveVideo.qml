import QtQuick
import QtMultimedia

// Your own video, without sound, over and over. Until it has a picture, and when it cannot be played, the still one below shows.
VideoOutput {
    id: out
    property bool go: false
    property bool shown: false
    fillMode: VideoOutput.PreserveAspectCrop; opacity: shown ? 1 : 0
    onGoChanged: turn()
    function turn() { if (go) player.play(); else if (shown) player.pause() }
    Connections { target: out.videoSink; function onVideoFrameChanged() { if (!out.shown && player.position > 0) { out.shown = true; out.turn() } } }
    MediaPlayer {
        id: player
        source: Picture.link(Live.video); videoOutput: out; loops: MediaPlayer.Infinite
        onErrorOccurred: (error, text) => { console.warn("video wallpaper:", text); out.shown = false }
        Component.onCompleted: out.turn()
    }
}
