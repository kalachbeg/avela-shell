import QtQuick
import QtQuick.Layouts
import "I18n.js" as T

// The letters of the clock in the bar, each choice written in its own.
SetCard {
    id: card
    icon: "preferences-desktop-font"; title: T.tr("Letters of the clock"); sub: T.tr("The clock and the weather in the bar")
    GridLayout {
        Layout.fillWidth: true; columns: width < 480 ? 2 : 3; columnSpacing: 10; rowSpacing: 10; uniformCellWidths: true
        Repeater {
            model: ClockFace.all
            SetTile {
                id: one; required property var modelData
                group: card.title; text: Faces.find(modelData[0]).name; brief: true; tall: 58; on: ClockFace.now[0] === modelData[0]; onHit: Prefs.set("face", modelData[0])
                Text { anchors.centerIn: parent; text: T.here().toString(new Date(), T.here().timeFormat(Locale.ShortFormat)); color: Theme.ink; font: ClockFace.letters(one.modelData, 1.5) }
            }
        }
    }
}
