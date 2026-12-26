import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import "I18n.js" as T

// What bar, dock and panels are made of, each kind shown in front of your own wallpaper.
SetCard {
    id: card
    icon: "preferences-desktop-theme"; title: T.tr("Surfaces"); sub: T.tr("Bar, dock, panels and menus are made of this.")
    property real clear: Prefs.clear
    property real grain: Prefs.grain
    // the shell reads a file: a few times a second is enough while a slider moves
    function keep(key, v) { v = Math.round(v * 100) / 100; card[key] = v; soon.todo = Object.assign({}, soon.todo, { [key]: v }); if (!soon.running) soon.start() }
    Timer { id: soon; property var todo: ({}); interval: 60; onTriggered: { const t = todo; todo = {}; for (const k in t) Prefs.set(k, t[k]) } }
    Component.onDestruction: { for (const k in soon.todo) Prefs.set(k, soon.todo[k]) }
    Connections { target: Prefs; function onClearChanged() { if (!soon.running) card.clear = Prefs.clear } function onGrainChanged() { if (!soon.running) card.grain = Prefs.grain } }

    RowLayout {
        Layout.fillWidth: true; spacing: 10
        Repeater {
            model: [["glass", T.tr("Glass")], ["noisy", T.tr("Noisy glass")], ["plain", T.tr("Plain")]]
            SetTile {
                id: tile
                required property var modelData
                property bool lit: false; onLitChanged: card.lit = lit      // the search led here
                group: T.tr("Surfaces"); text: modelData[1]; on: Theme.material.kind === modelData[0]; tall: Math.round(width * .5); onHit: Prefs.set("surface", modelData[0])
                Material { id: stuff; kind: tile.modelData[0]; wish: card.clear; rough: card.grain; base: Theme.base; ink: Theme.ink; soft: Theme.material.soft }
                Image { id: wall; anchors.fill: parent; source: Picture.source; sourceSize: Qt.size(480, 0); fillMode: Image.PreserveAspectCrop; asynchronous: true; mipmap: true }
                ClippingRectangle {      // a panel
                    id: pane; x: Math.round(parent.width * .13); y: Math.round(parent.height * .17); width: parent.width - 2 * x; height: parent.height - 2 * y; radius: 10; color: "transparent"
                    Image { visible: stuff.sheer; x: -pane.x; y: -pane.y; width: wall.width; height: wall.height; source: Picture.source; sourceSize: Qt.size(24, 0); fillMode: Image.PreserveAspectCrop; asynchronous: true }      // so few points that it is soft when stretched
                    Rectangle { anchors.fill: parent; radius: 10; color: stuff.surface; border { width: 1; color: stuff.edge } }
                    Grain { anchors.fill: parent; strength: stuff.grain }
                    Column {
                        x: 12; anchors.verticalCenter: parent.verticalCenter; width: parent.width - 24; spacing: 7
                        Text { text: Qt.locale().toString(new Date(), Qt.locale().timeFormat(Locale.ShortFormat)); color: Theme.ink; font.pixelSize: 15; font.weight: Font.DemiBold }
                        Row { spacing: 6; Rectangle { width: 34; height: 12; radius: 6; color: Theme.fill } Rectangle { width: 24; height: 12; radius: 6; color: Qt.alpha(Theme.ink, .14) } }
                    }
                }
            }
        }
    }
    SetLine {
        visible: Theme.material.kind !== "plain"; text: T.tr("Transparency"); sub: T.tr("Text always stays readable")
        SetSlide { Layout.fillWidth: false; Layout.preferredWidth: Math.min(300, card.width * .42); name: T.tr("Transparency"); by: .01 / Theme.material.most; value: Math.min(1, card.clear / Theme.material.most); label: Math.round(shown * Theme.material.most * 100) + "%"; onMoved: v => card.keep("clear", v * Theme.material.most) }
    }
    SetLine {
        visible: Theme.material.kind === "noisy"; text: T.tr("Grain"); sub: T.tr("How strongly it can be seen")
        SetSlide { Layout.fillWidth: false; Layout.preferredWidth: Math.min(300, card.width * .42); name: T.tr("Grain"); value: card.grain; onMoved: v => card.keep("grain", v) }
    }
}
