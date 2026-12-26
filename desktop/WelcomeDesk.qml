import QtQuick
import QtQuick.Layouts
import "I18n.js" as T

// Where bar and dock are when you work, and what else there is on the desktop.
WelcomeScroll {
    id: f; tall: all.implicitHeight
    property var win: null
    readonly property var ways: [["full", "away", T.tr("Makes way"), T.tr("The dock steps aside when a window needs the space.")], ["full", "always", T.tr("Always there"), T.tr("Bar and dock always stay in sight, like the taskbar in Windows.")], ["hidden", "hidden", T.tr("Hidden"), T.tr("All the room for your windows. The edge of the screen brings them back.")]]
    component Head: Text { Layout.fillWidth: true; color: Theme.ink; font.pixelSize: 14; font.weight: Font.DemiBold; elide: Text.ElideRight; Accessible.role: Accessible.Heading; Accessible.name: text }
    component Tiles: RowLayout { spacing: 10; uniformCellSizes: true }
    ColumnLayout {
        id: all; width: parent.width; spacing: 10
        Head { text: T.tr("Bar and dock") }
        Tiles { Repeater { model: f.ways; SetTile {
            id: way; required property var modelData
            group: T.tr("Bar and dock"); text: modelData[2]; Accessible.description: modelData[3]; on: Prefs.bar === modelData[0] && Prefs.dock === modelData[1]; tall: Math.round((width - 16) * 9 / 16)
            onHit: { Prefs.set("bar", modelData[0]); Prefs.set("dock", modelData[1]) }
            SetDesk { width: parent.width; bar: way.modelData[0]; dock: way.modelData[1]; filled: dock === "away"; window: dock !== "away" }
        } } }
        Text { Layout.fillWidth: true; text: f.ways.find(w => w[0] === Prefs.bar && w[1] === Prefs.dock)?.[3] ?? T.tr("You arranged them yourself in the settings."); color: Theme.dim; font.pixelSize: 13; wrapMode: Text.Wrap }
        Head { Layout.topMargin: 8; text: T.tr("Widgets") }
        Flow { Layout.fillWidth: true; spacing: 6
            Repeater { model: Widgets.kinds.filter(k => ["clock", "calendar", "weather", "notes", "music", "system"].includes(k.id)); SetPill {
                required property var modelData
                readonly property var mine: Widgets.list.filter(e => e.kind === modelData.id)
                text: modelData.name; on: Widgets.on && mine.length > 0; Accessible.role: Accessible.CheckBox; Accessible.checkable: true; Accessible.checked: on
                onHit: if (!on) { if (mine.length) Widgets.turn(); else Widgets.add(modelData.id, modelData.looks[0][0], modelData.first, f.win?.screen) } else mine.forEach(e => Widgets.remove(e.id))
            } }
        }
        Text { Layout.fillWidth: true; text: T.tr("Move them with the mouse, right click for more."); color: Theme.dim; font.pixelSize: 13; wrapMode: Text.Wrap }
        SetLine { Layout.topMargin: 6; icon: "weather-snow"; text: T.tr("Weather on the desktop"); SetChoice { model: [["off", T.tr("Off")], ["snow", T.tr("Snow")], ["rain", T.tr("Rain")]]; value: Prefs.weather; onPick: v => Prefs.set("weather", v) } }
    }
}
