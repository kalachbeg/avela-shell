import QtQuick
import QtQuick.Layouts
import QtQuick.Window
import "I18n.js" as T

// Your pet: who walks where. A click lets one out, another one calls it back.
SetPage {
    id: pg
    property string place: "dock"
    component Tile: Rectangle {
        id: one
        property string kind
        property string text
        property bool on: false
        property bool hanging: false
        signal hit()
        width: 104; height: 84; radius: 14; color: on ? Qt.alpha(Theme.accent, .15) : Qt.alpha(Theme.ink, over.containsMouse ? .09 : .04); border { width: on || activeFocus ? 2 : 1; color: activeFocus ? Theme.ink : on ? Theme.accent : Theme.line }
        Behavior on color { Tint {} }
        activeFocusOnTab: true; Accessible.role: Accessible.CheckBox; Accessible.name: text; Accessible.checkable: true; Accessible.checked: on; Accessible.focusable: true; Accessible.onPressAction: hit()
        Keys.onSpacePressed: hit(); Keys.onReturnPressed: hit(); Keys.onEnterPressed: hit()
        Loader { active: !one.hanging; anchors.horizontalCenter: parent.horizontalCenter; anchors.horizontalCenterOffset: 3; y: 6; sourceComponent: Pet { kind: one.kind; sample: true; k: 2 } }
        Item {
            visible: one.hanging; clip: true; anchors.horizontalCenter: parent.horizontalCenter; width: one.kind === "widow" ? 48 : 40; height: 60
            Image { visible: one.hanging; y: one.kind === "widow" ? 14 : -4; width: one.kind === "widow" ? 192 : 320; height: one.kind === "widow" ? 40 : 64; source: one.hanging ? Animals.sheet(one.kind) : ""; sourceSize: Animals.sharp(width, height, Screen.devicePixelRatio) }
            Rectangle { visible: one.kind === "widow"; x: 23; width: 1; height: 18; color: Theme.dim }
        }
        Text { anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 7 } width: parent.width - 8; horizontalAlignment: Text.AlignHCenter; elide: Text.ElideRight; text: one.text; color: Theme.ink; font.pixelSize: 11 }
        MouseArea { id: over; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: one.hit() }
    }
    component Tiles: Flow {
        id: tiles; property var kinds: []
        Layout.fillWidth: true; spacing: 8
        Repeater { model: tiles.kinds; Tile { required property var modelData; kind: modelData[0]; text: modelData[1]; on: Animals[pg.place].includes(kind); onHit: Animals.turn(pg.place, kind) } }
    }

    SetCard { icon: "preferences-desktop-emoticons"; title: T.tr("Who keeps you company?"); sub: T.tr("They play, walk and sleep. Click one to stroke it, or its toy to throw it.")
        SetLine { text: T.tr("Where"); sub: Animals[pg.place].map(Animals.name).join(", ") || T.tr("Nobody yet"); SetChoice { model: [["dock", T.tr("On the dock")], ["bar", T.tr("In the top bar")]]; value: pg.place; onPick: v => pg.place = v } }
        SetLine { text: T.tr("Cats") }
        Tiles { kinds: Animals.cats }
        SetLine { text: T.tr("Other animals"); sub: T.tr("Up to five in one place; the first one goes home when another comes") }
        Tiles { kinds: Animals.others }
    }
    SetCard { icon: "preferences-desktop-emoticons"; title: T.tr("Hanging from the top bar"); sub: T.tr("They come down, look around and go up again. A click sends them up at once.")
        Flow { Layout.fillWidth: true; spacing: 8; Repeater { model: Animals.hangers; Tile { required property var modelData; hanging: true; kind: modelData[0]; text: modelData[1]; on: Animals.hang.includes(kind); onHit: Animals.set("hang", on ? Animals.hang.filter(h => h !== kind) : [...Animals.hang, kind]) } } }
    }
    SetCard {
        SetLine { text: T.tr("Toys"); sub: T.tr("Each has something of its own to play with"); SetSwitch { name: T.tr("Toys"); on: Animals.toys; onHit: Animals.set("toys", !on) } }
        SetLine { text: T.tr("Size"); SetChoice { model: [["", T.tr("Medium")], ["large", T.tr("Large")]]; value: Animals.large ? "large" : ""; onPick: v => Animals.set("large", v === "large") } }
    }
}
