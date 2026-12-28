import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import "I18n.js" as T

// A light round the windows in the main colour, in place of their shadow. Off until somebody wants it.
SetCard {
    id: card
    visible: Colours.st.framed ?? false
    Component.onCompleted: Colours.refresh()
    icon: "preferences-system-windows"; title: T.tr("Light round the windows"); sub: T.tr("In your main colour, and it changes with it")
    GridLayout {
        Layout.fillWidth: true; columns: card.width < 560 ? 2 : 4; columnSpacing: 10; rowSpacing: 10; uniformCellWidths: true
        Repeater {
            model: [["off", T.tr("Off"), 0], ["line", T.tr("Thin line"), 5], ["soft", T.tr("Soft light"), 11], ["wide", T.tr("Wide light"), 20]]
            SetTile {
                id: way; required property var modelData
                group: card.title; text: modelData[1]; on: (Colours.st.glow ?? "off") === modelData[0]; tall: 76; onHit: Colours.glow(modelData[0])
                Image { anchors.fill: parent; source: Picture.source; sourceSize: Qt.size(480, 0); fillMode: Image.PreserveAspectCrop; asynchronous: true; mipmap: true }
                RectangularShadow { visible: way.modelData[2] > 0; anchors.fill: pane; radius: pane.radius; blur: way.modelData[2]; spread: 1; color: Theme.accent }
                Rectangle { id: pane; anchors.centerIn: parent; width: Math.round(parent.width * .56); height: 42; radius: 6; color: Theme.base; border { width: way.modelData[2] ? 0 : 1; color: Theme.edge } }
            }
        }
    }
    SetSame { command: "avela color glow " + (Colours.st.glow ?? "off") }
}
