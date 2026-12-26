import QtQuick
import QtQuick.Effects
import Quickshell.Widgets
import "I18n.js" as T

// A picture of one's own on the wallpaper: whole, as a print with a white rim, round, or like a window with an arch.
Widget {
    id: me
    readonly property bool paper: look === "print"
    readonly property bool has: sample || !!it.file && pic.status !== Image.Error
    words: it.file && !sample ? Picture.title(it.file) : T.tr("Choose a picture")
    more: [{ text: T.tr("Choose a picture") + " …", icon: "insert-image-symbolic", run: () => choose() }]
    function choose() { ask.active = false; ask.active = true }
    function hit() { if (sample) return; if (has) Qt.openUrlExternally(Picture.link(it.file)); else choose() }
    function put(url) { const f = decodeURIComponent(String(url).replace(/^file:\/\//, "")); if (f.startsWith("/")) change({ file: f }) }
    Loader { id: ask; active: false; source: "WidgetPick.qml"; onLoaded: item.open() }
    Connections { target: ask.item; ignoreUnknownSignals: true; function onPicked(url) { me.put(url) } }

    Item {
        id: card
        readonly property real side: Math.min(parent.width, parent.height)
        anchors.centerIn: parent; readonly property bool whole: me.look === "plain" || me.look === "arch"
        width: whole ? parent.width : side - 10; height: whole ? parent.height : side - 10; rotation: me.paper ? -2.5 : 0
        readonly property real arch: me.look === "arch" ? width / 2 : round
        readonly property real round: me.look === "round" ? width / 2 : me.paper ? 6 : Theme.radius + 6
        RectangularShadow { anchors.fill: parent; radius: me.look === "arch" ? width / 2 : card.round; blur: 30; offset.y: 8; color: "#59000000" }
        // turned as one picture, so its edges stay clean
        Item {
            anchors { fill: parent; margins: me.paper ? -2 : 0 } layer.enabled: me.paper; layer.smooth: true
            // paper is the light end of the theme
            Rectangle { visible: me.paper; anchors { fill: parent; margins: 2 } radius: 6; color: Ground.pale }
            ClippingRectangle {
                x: me.paper ? parent.width * .06 : 0; y: x; width: parent.width - 2 * x; height: me.paper ? parent.height * .8 : parent.height; radius: me.paper ? 3 : card.round; topLeftRadius: me.paper ? 3 : card.arch; topRightRadius: topLeftRadius
                color: me.has ? "transparent" : Qt.alpha(Theme.base, .9); border { width: me.has || me.paper ? 0 : 1; color: Theme.edge }
                Image { id: pic; anchors.fill: parent; source: me.sample ? Widgets.picture : me.it.file ? Picture.link(me.it.file) : ""; fillMode: Image.PreserveAspectCrop; asynchronous: true; autoTransform: true; smooth: true; mipmap: true; sourceSize: Qt.size(me.width * 1.5, me.height * 1.5); opacity: status === Image.Ready ? 1 : 0; Behavior on opacity { Glide {} } }
                Column {
                    visible: !me.has; anchors.centerIn: parent; width: parent.width - 24; spacing: 8
                    Icon { anchors.horizontalCenter: parent.horizontalCenter; implicitSize: 52; name: "applications-graphics" }
                    Text { width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.Wrap; text: me.it.file ? T.tr("The picture is gone") : T.tr("Choose a picture"); color: Theme.ink; font.pixelSize: 13; font.weight: Font.DemiBold }
                }
            }
        }
    }
    DropArea { anchors.fill: parent; keys: ["text/uri-list"]; enabled: !me.sample; onDropped: d => { if (d.hasUrls && d.urls.length) { me.put(d.urls[0]); d.accept(Qt.CopyAction) } } }
}
