import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import "I18n.js" as T

// What is behind the text of the terminal: glass of its own kind, or a plain colour. Each is shown in front of your own wallpaper.
SetCard {
    id: card
    readonly property var kept: Object.assign({ kind: "follow", clear: .7, grain: .5 }, Pets.st.look, Pets.asked.look)
    readonly property string kind: kept.kind
    property real clear: kept.clear
    property real grain: kept.grain
    readonly property color base: Pets.st.ground ?? Theme.base
    icon: "preferences-desktop-theme"; title: T.tr("Behind the text"); sub: T.tr("New windows use it, open ones keep what they have")
    corner: SetPill { text: T.tr("Open a terminal"); onHit: Start.go(["konsole"]) }
    function keep(more) { soon.stop(); Pets.set("look", Object.assign({}, kept, { clear: Math.round(clear * 100) / 100, grain: Math.round(grain * 100) / 100 }, more)) }
    Timer { id: soon; interval: 300; onTriggered: card.keep({}) }
    Component.onDestruction: if (soon.running) keep({})

    GridLayout {
        Layout.fillWidth: true; columns: card.width < 520 ? 2 : 3; columnSpacing: 10; rowSpacing: 10; uniformCellWidths: true
        Repeater {
            model: [["follow", T.tr("Like the desktop")], ["glass", T.tr("Frosted")], ["noisy", T.tr("Grainy")], ["matte", T.tr("Matte")], ["clear", T.tr("See-through")], ["plain", T.tr("One colour")]]
            SetTile {
                id: tile
                required property var modelData
                readonly property string look: modelData[0] === "follow" ? Theme.material.kind : modelData[0]
                group: card.title; text: modelData[1]; on: card.kind === modelData[0]; tall: Math.round(width * .5); onHit: card.keep({ kind: modelData[0] })
                Image { id: wall; anchors.fill: parent; source: Picture.source; sourceSize: Qt.size(480, 0); fillMode: Image.PreserveAspectCrop; asynchronous: true; mipmap: true }
                ClippingRectangle {      // a window
                    id: pane; x: Math.round(parent.width * .13); y: Math.round(parent.height * .17); width: parent.width - 2 * x; height: parent.height - 2 * y; radius: 10; color: "transparent"
                    Image { x: -pane.x; y: -pane.y; width: wall.width; height: wall.height; source: Picture.source; sourceSize: Qt.size(tile.look === "clear" && tile.modelData[0] !== "follow" ? 480 : 20, 0); fillMode: Image.PreserveAspectCrop; asynchronous: true }      // so few points that it is soft when stretched
                    Rectangle { anchors.fill: parent; color: Qt.alpha(card.base, tile.look === "plain" ? 1 : 1 - (tile.look === "matte" ? .3 : .6) * (tile.modelData[0] === "follow" ? .5 : card.clear)) }
                    Grain { anchors.fill: parent; strength: tile.look === "noisy" ? tile.modelData[0] === "follow" ? Theme.grain : card.grain * .5 : 0 }
                    Text { x: 10; y: 7; text: "> ls"; color: Pets.st.ink ?? Theme.ink; font { family: Pets.st.font ?? "monospace"; pixelSize: 12 } }
                }
            }
        }
    }
    SetLine { visible: !["follow", "plain"].includes(card.kind); text: T.tr("Transparency"); sub: T.tr("Text always stays readable")
        SetSlide { Layout.fillWidth: false; Layout.preferredWidth: Math.min(300, card.width * .42); name: T.tr("Transparency"); value: card.clear; onMoved: v => { card.clear = v; soon.restart() } } }
    SetLine { visible: card.kind === "noisy"; text: T.tr("Grain")
        SetSlide { Layout.fillWidth: false; Layout.preferredWidth: Math.min(300, card.width * .42); name: T.tr("Grain"); value: card.grain; onMoved: v => { card.grain = v; soon.restart() } } }
    SetBlur { across: card.width; visible: ["glass", "noisy", "matte"].includes(card.kind) }
}
