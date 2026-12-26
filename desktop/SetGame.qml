import QtQuick
import QtQuick.Layouts
import Quickshell
import "I18n.js" as T

SetCard {
    id: card
    icon: "input-gaming"; title: T.tr("Game mode"); sub: T.tr("Gives the computer to the game. Afterwards everything is as before.")
    SetLine { text: T.tr("By itself"); sub: T.tr("When a game fills the screen"); SetSwitch { name: T.tr("By itself"); on: Game.auto; onHit: Game.set("auto", !on) } }
    SetLine { text: T.tr("Pause the blur"); sub: T.tr("Glass behind windows costs the graphics card some work"); SetSwitch { name: T.tr("Pause the blur"); on: Game.effects; onHit: Game.set("effects", !on) } }
    SetLine { text: T.tr("Full power"); sub: T.tr("Where the computer has power profiles"); SetSwitch { name: T.tr("Full power"); on: Game.power; onHit: Game.set("power", !on) } }
    SetLine { text: T.tr("Keep the screen on"); SetSwitch { name: T.tr("Keep the screen on"); on: Game.awake; onHit: Game.set("awake", !on) } }
    SetLine { text: T.tr("My games"); sub: T.tr("Only for games that are not found by themselves"); SetPill { text: T.tr("Add"); on: more.open; Accessible.name: T.tr("My games") + ": " + T.tr("Add"); onHit: { more.open = !more.open; if (more.open) { find.text = ""; find.input.forceActiveFocus() } } } }
    Repeater {
        model: Game.yes
        SetLine { id: mine; required property string modelData; readonly property var app: DesktopEntries.heuristicLookup(modelData); icon: app?.icon || "input-gaming"; text: app?.name ?? modelData; SetPill { text: T.tr("Remove"); Accessible.name: T.tr("Remove") + ": " + mine.text; onHit: Game.turn(mine.modelData) } }
    }
    SetField { id: find; visible: more.open; Layout.fillWidth: true; icon: "search-symbolic"; hint: T.tr("Search"); input.Keys.onEscapePressed: more.open = false; onAccepted: if (text && more.count) { Game.turn(more.model[0].id); more.open = false } }
    ListView {
        id: more; property bool open: false
        visible: open && count > 0; Layout.fillWidth: true; implicitHeight: Math.min(230, contentHeight); clip: true; spacing: 4; boundsBehavior: Flickable.StopAtBounds
        model: open ? (find.text.trim() ? Search.find(find.text) : Search.all).filter(a => !Game.yes.includes(a.id)) : []
        delegate: SetRow { required property var modelData; width: ListView.view.width; link: true; icon: modelData.icon; text: modelData.name; onHit: { Game.turn(modelData.id); more.open = false } }
    }
}
