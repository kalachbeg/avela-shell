import QtQuick
import QtQuick.Effects
import Quickshell.Services.Mpris
import Quickshell.Widgets
import "I18n.js" as T

// What is playing, with its cover. The way through the song is counted once a second, and only in the large form while it plays.
Widget {
    id: me
    readonly property var player: Mpris.players.values.find(p => p.isPlaying) ?? Mpris.players.values.find(p => p.trackTitle) ?? null
    readonly property bool there: sample || !!player && player.trackTitle !== ""
    readonly property bool playing: sample || !!player?.isPlaying
    readonly property string title: there && !sample ? player.trackTitle : T.tr("Title of the song")
    readonly property string artist: there && !sample ? player.trackArtist : T.tr("Who sings it")
    readonly property url art: sample ? Widgets.picture : /^(https:|file:|data:image)/.test(player?.trackArtUrl ?? "") ? player.trackArtUrl : ""
    readonly property real length: sample ? 214 : player?.lengthSupported ? player.length : 0
    property real at: sample ? 81 : 0
    words: there ? title + (artist ? ", " + artist : "") : T.tr("Nothing is playing")
    function hit() { if (sample) return; if (player?.canRaise) player.raise(); else if (player?.canTogglePlaying) player.togglePlaying() }
    function look() { if (!sample) at = player?.positionSupported ? player.position : 0 }
    onTitleChanged: look()
    onPlayingChanged: look()
    onSeenChanged: if (seen) look()
    Timer { running: me.size === "l" && me.seen && me.playing && !me.sample; interval: 1000; repeat: true; triggeredOnStart: true; onTriggered: me.look() }
    function clock(s) { return Math.floor(s / 60) + ":" + String(Math.floor(s % 60)).padStart(2, "0") }

    component Cover: ClippingRectangle {
        property real fine: 200
        radius: 12; color: Qt.alpha(me.ink, .12)
        Icon { anchors.centerIn: parent; implicitSize: Math.min(64, parent.width * .5); name: "audio-x-generic"; visible: pic.status !== Image.Ready }
        Image { id: pic; anchors.fill: parent; source: me.art; fillMode: Image.PreserveAspectCrop; asynchronous: true; sourceSize: Qt.size(parent.fine * 1.5, parent.fine * 1.5) }
    }
    component Key: CalRound {
        property bool can: true
        activeFocusOnTab: false; color: hot.hovered ? Qt.alpha(me.ink, .22) : Qt.alpha(me.ink, .12); opacity: can ? 1 : .4; HoverHandler { id: hot }
    }
    component Keys: Row {
        id: keys
        property real one: 32
        spacing: 6
        Key { width: keys.one; height: width; anchors.verticalCenter: parent.verticalCenter; icon: "media-skip-backward-symbolic"; tip: T.tr("Previous"); can: me.sample || !!me.player?.canGoPrevious; onHit: if (!me.sample && can) me.player.previous() }
        Key { width: keys.one + 8; height: width; icon: me.playing ? "media-playback-pause-symbolic" : "media-playback-start-symbolic"; tip: T.tr("Play/pause"); can: me.sample || !!me.player?.canTogglePlaying; onHit: if (!me.sample && can) me.player.togglePlaying() }
        Key { width: keys.one; height: width; anchors.verticalCenter: parent.verticalCenter; icon: "media-skip-forward-symbolic"; tip: T.tr("Next"); can: me.sample || !!me.player?.canGoNext; onHit: if (!me.sample && can) me.player.next() }
    }
    component Names: Column {
        property int px: 14
        Text { width: parent.width; text: me.title; color: me.ink; font.pixelSize: parent.px; font.weight: Font.DemiBold; elide: Text.ElideRight; textFormat: Text.PlainText }
        Text { width: parent.width; visible: text !== ""; text: me.artist; color: me.dim; font.pixelSize: parent.px - 2; elide: Text.ElideRight; textFormat: Text.PlainText }
    }

    Column {
        visible: !me.there; anchors.centerIn: parent; spacing: 8
        Icon { anchors.horizontalCenter: parent.horizontalCenter; implicitSize: me.size === "m" ? 36 : 56; name: "elisa"; opacity: .75 }
        Text { text: T.tr("Nothing is playing"); color: me.dim; font.pixelSize: 13 }
    }
    // small: the cover fills it, the names lie on its lower end
    ClippingRectangle {
        visible: me.there && me.size === "s"; anchors { fill: parent; margins: 1 } radius: Theme.radius + 5; color: "transparent"
        Cover { anchors.fill: parent; radius: 0; fine: 230; color: "transparent" }
        Rectangle { anchors { left: parent.left; right: parent.right; bottom: parent.bottom } height: 150; gradient: Gradient { GradientStop { position: 0; color: Qt.alpha(me.back, 0) } GradientStop { position: .55; color: Qt.alpha(me.back, .82) } GradientStop { position: 1; color: Qt.alpha(me.back, .94) } } }
        Names { x: 15; width: parent.width - 30; anchors { bottom: parent.bottom; bottomMargin: 60 } }
        Keys { x: 13; anchors { bottom: parent.bottom; bottomMargin: 13 } }
    }
    Item {
        visible: me.there && me.size === "m"; anchors { fill: parent; margins: 12 }
        Cover { id: side; height: parent.height; width: height; fine: 90 }
        Names { anchors { left: side.right; leftMargin: 14; right: parent.right } y: 3 }
        Keys { anchors { left: side.right; leftMargin: 12; bottom: parent.bottom } one: 30 }
    }
    Item {
        visible: me.there && me.size === "l"; anchors { fill: parent; margins: 16 }
        Cover { width: parent.width; height: parent.height - 122; fine: 320 }
        Names { id: big; y: parent.height - 110; width: parent.width - 132; px: 15 }
        Keys { anchors { right: parent.right; verticalCenter: big.verticalCenter } }
        Rectangle {
            id: way; visible: me.length > 0; y: parent.height - 34; width: parent.width; height: 5; radius: 2.5; color: Qt.alpha(me.ink, .14)
            Rectangle { height: 5; radius: 2.5; width: Math.max(5, parent.width * Math.min(1, me.at / Math.max(1, me.length))); color: me.tint }
            MouseArea { anchors { fill: parent; margins: -8 } enabled: !me.sample && !!me.player?.canSeek; onClicked: e => { me.player.position = Math.max(0, Math.min(1, (e.x - 8) / way.width)) * me.length; me.look() } }
        }
        Text { visible: way.visible; anchors { left: parent.left; bottom: parent.bottom } text: me.clock(me.at); color: me.dim; font.pixelSize: 11; font.features: { "tnum": 1 } }
        Text { visible: way.visible; anchors { right: parent.right; bottom: parent.bottom } text: me.clock(me.length); color: me.dim; font.pixelSize: 11; font.features: { "tnum": 1 } }
    }
}
