import QtQuick
import QtQuick.Effects

// A widget to look at: with an example in it, on its plate. It does nothing when it is clicked.
Item {
    id: me
    property var it: ({})
    readonly property var kind: Widgets.kind(it.kind)
    readonly property bool round: skin.round
    WidgetSkin { id: skin; it: me.kind ? me.it : ({ kind: "clock", look: "thin" }); under: Ground.all }
    Rectangle { visible: skin.plate; anchors.centerIn: parent; width: me.round ? Math.min(parent.width, parent.height) : parent.width; height: me.round ? width : parent.height; radius: me.round ? width / 2 : Theme.radius + 6; color: skin.ground === "tint" ? skin.sheet : Qt.alpha(Theme.base, skin.ground === "solid" ? 1 : .86); border { width: skin.ground === "tint" ? 0 : 1; color: Theme.edge } }
    Loader {
        id: load; anchors.fill: parent; asynchronous: true; enabled: false
        source: me.kind ? "Widget" + me.it.kind[0].toUpperCase() + me.it.kind.slice(1) + ".qml" : ""
        onLoaded: {
            item.sample = true; item.it = Qt.binding(() => me.it); skin.dress(item)
        }
        layer.enabled: !skin.plate && !skin.own
        layer.effect: MultiEffect { shadowEnabled: true; shadowColor: skin.free.back; shadowOpacity: .8; shadowBlur: .7; blurMax: 24; autoPaddingEnabled: true }
    }
}
