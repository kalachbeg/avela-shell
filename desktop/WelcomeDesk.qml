import QtQuick
import QtQuick.Layouts
import "I18n.js" as T

// Where bar and dock are when you work, and what else there is on the desktop.
Item {
    id: f
    readonly property var ways: [["full", "away", T.tr("Makes way"), T.tr("The dock steps aside when a window needs the space.")], ["full", "always", T.tr("Always there"), T.tr("Bar and dock always stay in sight, like the taskbar in Windows.")], ["hidden", "hidden", T.tr("Hidden"), T.tr("All the room for your windows. The edge of the screen brings them back.")]]
    component Head: Text { Layout.fillWidth: true; color: Theme.ink; font.pixelSize: 14; font.weight: Font.DemiBold; elide: Text.ElideRight; Accessible.role: Accessible.Heading; Accessible.name: text }
    component Tiles: RowLayout { spacing: 10; uniformCellSizes: true }
    Flickable {
        id: view; anchors.fill: parent; clip: true; contentHeight: all.implicitHeight; boundsBehavior: Flickable.StopAtBounds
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
            Head { Layout.topMargin: 8; text: T.tr("Weather on the desktop") }
            Tiles { Repeater { model: [["off", T.tr("Off")], ["snow", T.tr("Snow")], ["rain", T.tr("Rain")]]; SetTile {
                id: sky; required property var modelData
                group: T.tr("Weather on the desktop"); text: modelData[1]; on: Prefs.weather === modelData[0]; tall: Math.round((width - 16) * 7 / 16); onHit: Prefs.set("weather", modelData[0])
                SetDesk { width: parent.width; anchors.verticalCenter: parent.verticalCenter; weather: sky.modelData[0]; bar: "hidden"; dock: "hidden" }
            } } }
        }
    }
    SetScroll { view: view; anchors.rightMargin: -14 }
}
