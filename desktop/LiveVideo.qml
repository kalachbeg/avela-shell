import QtQuick
import QtMultimedia

// Your own video, without sound, over and over. Until it has a picture, and when it cannot be played, the still one below shows.
VideoOutput {
    id: out
    property bool go: false
    property bool shown: false
    readonly property string best: Live.light || Live.video
    property string file: best
    property int last: 0
    fillMode: VideoOutput.PreserveAspectCrop; opacity: shown ? 1 : 0
    onGoChanged: turn()
    // the lighter copy takes over when the video starts again, where nobody sees it
    Component.onCompleted: file = best
    onBestChanged: if (!shown || !go || file !== Live.video) change()
    function change() { if (file === best) return; shown = false; last = 0; file = best; turn() }
    function turn() { if (go) player.play(); else if (shown) player.pause() }
    Connections { target: out.videoSink; function onVideoFrameChanged() { Beat.tap(); if (!out.shown && player.position > 0) { out.shown = true; out.turn() } } }
    MediaPlayer {
        id: player
        source: Picture.link(out.file); videoOutput: out; loops: MediaPlayer.Infinite
        onPositionChanged: position => { const again = position < out.last - 200; out.last = position; if (again) out.change() }
        onErrorOccurred: (error, text) => { console.warn("video wallpaper:", text); out.shown = false; if (out.file === Live.light) Live.light = "" }
        Component.onCompleted: out.turn()
    }
}
