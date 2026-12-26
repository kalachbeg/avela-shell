import QtQuick
import QtQuick.Effects

// A widget to look at: with an example in it, on its plate. It does nothing when it is clicked.
Item {
    id: me
    property var it: ({})
    readonly property var kind: Widgets.kind(it.kind)
    readonly property bool round: it.look === "hands"
    readonly property bool plate: round || kind !== null && it.look !== "open" && it.kind !== "photo" && !kind.bare
    readonly property var free: Ground.ink(Ground.all)
    Rectangle { visible: me.plate; anchors.centerIn: parent; width: me.round ? Math.min(parent.width, parent.height) : parent.width; height: me.round ? width : parent.height; radius: me.round ? width / 2 : Theme.radius + 6; color: Qt.alpha(Theme.base, .86); border { width: 1; color: Theme.edge } }
    Loader {
        id: load; anchors.fill: parent; asynchronous: true; enabled: false
        source: me.kind ? "Widget" + me.it.kind[0].toUpperCase() + me.it.kind.slice(1) + ".qml" : ""
        onLoaded: {
            item.sample = true; item.it = Qt.binding(() => me.it); item.plate = Qt.binding(() => me.plate)
            item.ink = Qt.binding(() => me.plate ? Theme.ink : me.free.ink); item.dim = Qt.binding(() => me.plate ? Theme.dim : Qt.alpha(me.free.ink, .86)); item.back = Qt.binding(() => me.plate ? Theme.base : me.free.back)
            item.tint = Qt.binding(() => me.plate ? Theme.accent : Ground.tint(me.free))
        }
        layer.enabled: !me.plate && me.it.kind !== "photo"
        layer.effect: MultiEffect { shadowEnabled: true; shadowColor: me.free.back; shadowOpacity: .8; shadowBlur: .7; blurMax: 24; autoPaddingEnabled: true }
    }
}
