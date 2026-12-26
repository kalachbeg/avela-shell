import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import "I18n.js" as T

// The glass of the whole desktop: on or off, what kind, and how much shows through. Each kind is shown in front of your own wallpaper.
SetCard {
    id: card
    readonly property bool on: !Theme.material.plain
    icon: "preferences-desktop-theme"; title: T.tr("Glass"); sub: T.tr(on ? "Bar, dock, menus and windows let the wallpaper shine through." : "Everything is solid, and nothing is blurred.")
    corner: SetSwitch { on: card.on; name: T.tr("Glass"); onHit: { if (card.on) { Prefs.set("pane", Theme.material.kind); Prefs.set("surface", "plain") } else Prefs.set("surface", Prefs.pane) } }
    property real clear: Math.max(.25, Prefs.clear)
    // the shell reads a file: a few times a second is enough while a slider moves
    function keep(v) { clear = Math.round(v * 100) / 100; if (!soon.running) soon.start() }
    Timer { id: soon; interval: 60; onTriggered: Prefs.set("clear", card.clear) }
    Component.onDestruction: if (soon.running) Prefs.set("clear", clear)
    Connections { target: Prefs; function onClearChanged() { if (!soon.running) card.clear = Math.max(.25, Prefs.clear) } }
    property color ground: Theme.material.worst      // of the wallpaper, the spot that is hardest to read on
    Sample { parent: card; source: card.on ? Picture.source : ""; onRead: m => card.ground = m.soft.reduce(Behind.harder) }

    RowLayout {
        visible: card.on; Layout.fillWidth: true; spacing: 10
        Repeater {
            model: [["glass", T.tr("Frosted")], ["clear", T.tr("See-through")], ["noisy", T.tr("Grainy")]]
            SetTile {
                id: tile
                required property var modelData
                property bool lit: false; onLitChanged: card.lit = lit      // the search led here
                group: T.tr("Glass"); text: modelData[1]; on: Theme.material.kind === modelData[0]; tall: Math.round(width * .5); onHit: Prefs.set("surface", modelData[0])
                Material { id: stuff; kind: tile.modelData[0]; wish: card.clear; rough: Prefs.grain; base: Theme.base; ink: Theme.ink; soft: Theme.material.soft }
                Image { id: wall; anchors.fill: parent; source: Picture.source; sourceSize: Qt.size(480, 0); fillMode: Image.PreserveAspectCrop; asynchronous: true; mipmap: true }
                ClippingRectangle {      // a panel
                    id: pane; x: Math.round(parent.width * .13); y: Math.round(parent.height * .17); width: parent.width - 2 * x; height: parent.height - 2 * y; radius: 10; color: "transparent"
                    Image { x: -pane.x; y: -pane.y; width: wall.width; height: wall.height; source: Picture.source; sourceSize: Qt.size(stuff.kind === "clear" ? 56 : 20, 0); fillMode: Image.PreserveAspectCrop; asynchronous: true }      // so few points that it is soft when stretched
                    Rectangle { anchors.fill: parent; color: stuff.fill(card.ground) }
                    Grain { anchors.fill: parent; strength: stuff.grain }
                    Column {
                        x: 12; anchors.verticalCenter: parent.verticalCenter; width: parent.width - 24; spacing: 7
                        Text { text: Qt.locale().toString(new Date(), Qt.locale().timeFormat(Locale.ShortFormat)); color: Theme.ink; font.pixelSize: 15; font.weight: Font.DemiBold }
                        Row { spacing: 6; Rectangle { width: 34; height: 12; radius: 6; color: Theme.fill } Rectangle { width: 24; height: 12; radius: 6; color: Qt.alpha(Theme.ink, .14) } }
                    }
                }
                Rectangle { id: shape; anchors.fill: pane; radius: 10; visible: false }
                Item { anchors.fill: pane; Rim { pane: shape; material: stuff; room: 14 } }
            }
        }
    }
    SetLine {
        visible: card.on; text: T.tr("Transparency"); sub: T.tr("Text always stays readable")
        SetSlide { Layout.fillWidth: false; Layout.preferredWidth: Math.min(300, card.width * .42); name: T.tr("Transparency"); value: (card.clear - .25) / .75; onMoved: v => card.keep(.25 + v * .75) }
    }
    SetBlur { across: card.width; visible: card.on }
}
