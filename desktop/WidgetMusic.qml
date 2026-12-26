import QtQuick
import Quickshell.Services.Pipewire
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
    function measure() { if (!sample) at = player?.positionSupported ? player.position : 0 }
    onTitleChanged: measure()
    onPlayingChanged: measure()
    onSeenChanged: if (seen) measure()
    Timer { running: (me.size === "l" || ["disc", "wide"].includes(me.look)) && me.seen && me.playing && !me.sample; interval: 1000; repeat: true; triggeredOnStart: true; onTriggered: me.measure() }
    function clock(s) { return Math.floor(s / 60) + ":" + String(Math.floor(s % 60)).padStart(2, "0") }

    component Cover: ClippingRectangle {
        id: cover
        property real fine: 200
        radius: 12; color: Qt.alpha(me.ink, .12)
        Icon { anchors.centerIn: parent; implicitSize: Math.min(64, parent.width * .5); name: "audio-x-generic"; visible: pic.status !== Image.Ready }
        Image { id: pic; anchors.fill: parent; source: me.art; fillMode: Image.PreserveAspectCrop; asynchronous: true; sourceSize: Qt.size(cover.fine * 1.5, cover.fine * 1.5) }
    }
    component Keys: Row {
        id: keys
        property real one: 32
        spacing: 8
        WidgetKey { of: me; width: keys.one; anchors.verticalCenter: parent.verticalCenter; icon: "media-skip-backward-symbolic"; tip: T.tr("Previous"); can: me.sample || !!me.player?.canGoPrevious; onHit: if (!me.sample) me.player.previous() }
        WidgetKey { of: me; full: true; width: keys.one + 10; icon: me.playing ? "media-playback-pause-symbolic" : "media-playback-start-symbolic"; tip: T.tr("Play/pause"); can: me.sample || !!me.player?.canTogglePlaying; onHit: if (!me.sample) me.player.togglePlaying() }
        WidgetKey { of: me; width: keys.one; anchors.verticalCenter: parent.verticalCenter; icon: "media-skip-forward-symbolic"; tip: T.tr("Next"); can: me.sample || !!me.player?.canGoNext; onHit: if (!me.sample) me.player.next() }
    }
    component Names: Column {
        property int px: 14
        Text { width: parent.width; text: me.title; color: me.ink; font { family: me.face(); variableAxes: me.axes(undefined, Font.DemiBold); pixelSize: parent.px; weight: Font.DemiBold } elide: Text.ElideRight; textFormat: Text.PlainText }
        Text { width: parent.width; visible: text !== ""; text: me.artist; color: me.dim; font.family: me.face(); font.variableAxes: me.axes(undefined, 500); font.pixelSize: parent.px - 1; elide: Text.ElideRight; textFormat: Text.PlainText }
    }

    Column {
        visible: !me.there; anchors.centerIn: parent; spacing: 8
        Icon { anchors.horizontalCenter: parent.horizontalCenter; implicitSize: me.size === "m" && me.look === "cover" ? 34 : 56; name: "elisa" }
        Text { text: T.tr("Nothing is playing"); color: me.dim; font.family: me.face(); font.variableAxes: me.axes(undefined, 500); font.pixelSize: 13 }
    }
    // small: the cover fills it, the names lie on its lower end
    ClippingRectangle {
        visible: me.there && me.look === "cover" && me.size === "s"; anchors { fill: parent; margins: 1 } radius: Theme.radius + 5; color: "transparent"
        Cover { anchors.fill: parent; radius: 0; fine: 230; color: "transparent" }
        Rectangle { anchors { left: parent.left; right: parent.right; bottom: parent.bottom } height: 150; gradient: Gradient { GradientStop { position: 0; color: Qt.alpha(me.back, 0) } GradientStop { position: .55; color: Qt.alpha(me.back, .82) } GradientStop { position: 1; color: Qt.alpha(me.back, .94) } } }
        Names { x: 15; width: parent.width - 30; anchors { bottom: parent.bottom; bottomMargin: 60 } }
        Keys { x: 13; anchors { bottom: parent.bottom; bottomMargin: 13 } }
    }
    Item {
        visible: me.there && me.look === "cover" && me.size === "m"; anchors { fill: parent; margins: 12 }
        Cover { id: side; height: parent.height; width: height; fine: 90 }
        Names { anchors { left: side.right; leftMargin: 14; right: parent.right } y: 3 }
        Keys { anchors { left: side.right; leftMargin: 12; bottom: parent.bottom } one: 30 }
    }
    Item {
        visible: me.there && me.look === "cover" && me.size === "l"; anchors { fill: parent; margins: 16 }
        Cover { width: parent.width; height: parent.height - 122; fine: 320 }
        Names { id: big; y: parent.height - 110; width: parent.width - 132; px: 15 }
        Keys { anchors { right: parent.right; verticalCenter: big.verticalCenter } }
        Rectangle {
            id: way; visible: me.length > 0; y: parent.height - 34; width: parent.width; height: 5; radius: 2.5; color: Qt.alpha(me.ink, .14)
            Rectangle { height: 5; radius: 2.5; width: Math.max(5, parent.width * Math.min(1, me.at / Math.max(1, me.length))); color: me.tint }
            MouseArea { anchors { fill: parent; margins: -8 } enabled: !me.sample && !!me.player?.canSeek; onClicked: e => { me.player.position = Math.max(0, Math.min(1, (e.x - 8) / way.width)) * me.length; me.measure() } }
        }
        Text { visible: way.visible; anchors { left: parent.left; bottom: parent.bottom } text: me.clock(me.at); color: me.dim; font.pixelSize: 11; font.features: { "tnum": 1 } }
        Text { visible: way.visible; anchors { right: parent.right; bottom: parent.bottom } text: me.clock(me.length); color: me.dim; font.pixelSize: 11; font.features: { "tnum": 1 } }
    }

    // ---- a record with the cover on its label; the arm of light around it is the way through the song
    Item {
        id: deck
        visible: me.there && me.look === "disc"; anchors { fill: parent; margins: me.size === "s" ? 14 : 18 }
        readonly property real side: me.size === "s" ? Math.min(width, height) : height
        Rectangle {
            id: disc; width: deck.side; height: width; radius: width / 2; anchors.horizontalCenter: me.size === "s" ? parent.horizontalCenter : undefined; color: "#15141a"
            Repeater { model: 5; Rectangle { required property int index; anchors.centerIn: parent; width: disc.width * (.92 - index * .085); height: width; radius: width / 2; color: "transparent"; border { width: 1; color: "#14ffffff" } } }
            Cover { anchors.centerIn: parent; width: disc.width * .5; height: width; radius: width / 2; fine: 130; color: "#33303a" }
            Rectangle { anchors.centerIn: parent; width: 13; height: 13; radius: 6.5; color: "#15141a"; border { width: 2; color: "#40ffffff" } }
            WidgetRing { anchors.fill: parent; thick: 5; visible: me.length > 0; value: 100 * me.at / Math.max(1, me.length); ink: "transparent"; tint: me.ground === "tint" ? me.back : me.tint }
            MouseArea { anchors.fill: parent; enabled: me.size === "s" && !me.sample; cursorShape: Qt.PointingHandCursor; onClicked: if (me.player?.canTogglePlaying) me.player.togglePlaying() }
        }
        Item {
            visible: me.size !== "s"; anchors { left: disc.right; leftMargin: 24; right: parent.right; top: parent.top; bottom: parent.bottom }
            Names { width: parent.width; y: 14; px: 18; spacing: 3 }
            Keys { anchors.bottom: parent.bottom; anchors.bottomMargin: 10; one: 36 }
        }
    }

    // ---- the song as a headline
    Item {
        visible: me.there && me.look === "title"; anchors { fill: parent; margins: 22; topMargin: 18; bottomMargin: 18 }
        Text {
            id: head; width: parent.width; height: parent.height - 62; text: me.title; color: me.ink; wrapMode: Text.Wrap; elide: Text.ElideRight; lineHeight: .92; textFormat: Text.PlainText; renderType: Text.CurveRendering
            fontSizeMode: Text.Fit; minimumPixelSize: 20; font { family: me.face("grotesk"); variableAxes: me.axes("grotesk", me.weight("grotesk")); weight: me.weight("grotesk"); pixelSize: me.size === "l" ? 58 : 44; letterSpacing: -.8 }
        }
        Text { anchors { left: parent.left; right: k.left; rightMargin: 12; verticalCenter: k.verticalCenter } text: me.artist; color: me.tint; elide: Text.ElideRight; textFormat: Text.PlainText; font { family: me.face("grotesk"); variableAxes: me.axes("grotesk", Font.DemiBold); pixelSize: 16; weight: Font.DemiBold } }
        Keys { id: k; anchors { right: parent.right; bottom: parent.bottom } one: 32 }
    }

    // ---- a wide player: the cover, the way through the song, the buttons
    Item {
        id: broad
        readonly property bool tall: me.size === "l"
        visible: me.there && me.look === "wide"; anchors { fill: parent; margins: tall ? 18 : 13 }
        Cover { id: art; width: parent.height; height: width; radius: broad.tall ? 14 : 11; fine: 220 }
        Names { anchors { left: art.right; leftMargin: broad.tall ? 22 : 16; right: broad.tall ? parent.right : but.left; rightMargin: broad.tall ? 0 : 14 } y: broad.tall ? 10 : 6; px: broad.tall ? 18 : 15; spacing: 2 }
        Item {
            id: song
            visible: me.length > 0; anchors { left: art.right; leftMargin: broad.tall ? 22 : 16; right: broad.tall ? parent.right : but.left; rightMargin: broad.tall ? 0 : 14 } y: broad.tall ? 82 : parent.height - 14; height: 6
            Rectangle { width: parent.width; height: 6; radius: 3; color: Qt.alpha(me.ink, .16) }
            Rectangle { width: Math.max(6, parent.width * Math.min(1, me.at / Math.max(1, me.length))); height: 6; radius: 3; color: me.tint }
            Text { visible: broad.tall; y: 13; text: me.clock(me.at); color: me.dim; font { family: me.face(); variableAxes: me.axes(undefined, Font.Medium); pixelSize: 12; weight: Font.Medium; features: ({ "tnum": 1 }) } }
            Text { visible: broad.tall; y: 13; anchors.right: parent.right; text: me.clock(me.length); color: me.dim; font { family: me.face(); variableAxes: me.axes(undefined, Font.Medium); pixelSize: 12; weight: Font.Medium; features: ({ "tnum": 1 }) } }
            MouseArea { anchors { fill: parent; margins: -8 } enabled: !me.sample && !!me.player?.canSeek; onClicked: e => { me.player.position = Math.max(0, Math.min(1, (e.x - 8) / song.width)) * me.length; me.measure() } }
        }
        Keys { id: but; one: broad.tall ? 36 : 32; x: broad.tall ? art.width + 22 + (parent.width - art.width - 22 - width) / 2 : parent.width - width; y: broad.tall ? parent.height - height - 2 : (parent.height - height) / 2 }
    }

    // ---- dots that rise with the sound; they listen only while something plays and they can be seen
    Item {
        id: dots
        readonly property bool on: me.look === "level" && me.there
        readonly property int many: me.size === "l" ? 36 : 26
        readonly property int high: me.size === "l" ? 9 : 5
        readonly property real one: width / many
        property var heights: Array.from({ length: many }, (_, i) => me.sample ? 2 + Math.round((high - 2) * Math.abs(Math.sin(i * .55) * Math.cos(i * .21))) : 1)
        visible: on; anchors { fill: parent; margins: 18; topMargin: me.size === "l" ? 20 : 14; bottomMargin: me.size === "l" ? 20 : 14 }
        Names { visible: me.size === "l"; width: parent.width; px: 17; spacing: 2 }
        Text { visible: me.size !== "l"; width: parent.width; text: me.title; color: me.ink; elide: Text.ElideRight; textFormat: Text.PlainText; font { family: me.face(); variableAxes: me.axes(undefined, Font.DemiBold); pixelSize: 13; weight: Font.DemiBold } }
        Loader {
            active: dots.on && me.seen && me.playing && !me.sample && Theme.pace > 0 && !Game.on
            sourceComponent: Item {
                PwNodePeakMonitor { id: ear; node: Pipewire.defaultAudioSink; enabled: true }
                PwObjectTracker { objects: [Pipewire.defaultAudioSink] }
                // eight times a second the newest comes in on the right
                Timer { interval: 125; running: true; repeat: true; onTriggered: dots.heights = [...dots.heights.slice(1), 1 + Math.round((dots.high - 1) * Math.min(1, Math.sqrt(Math.max(0, ear.peak))))] }
            }
        }
        Row {
            anchors.bottom: parent.bottom
            Repeater {
                model: dots.on ? dots.many : 0
                // all dots are always there, the column only shows more or fewer of them
                Item { id: bar; required property int index; width: dots.one; height: dots.one * dots.high
                    Item { anchors.bottom: parent.bottom; width: parent.width; height: dots.one * (dots.heights[bar.index] ?? 1); clip: true
                        Column { anchors.bottom: parent.bottom; Repeater { model: dots.high; Item { required property int index; width: dots.one; height: dots.one; Rectangle { anchors.centerIn: parent; width: dots.one * .62; height: width; radius: width / 2; color: index >= dots.high - 2 ? me.tint : me.ink } } } } } }
            }
        }
    }
}
