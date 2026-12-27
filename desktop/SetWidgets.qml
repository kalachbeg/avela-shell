import QtQuick
import QtQuick.Layouts
import Quickshell
import "I18n.js" as T

// The widgets on the desktop: all of them on or off, a new one, and for each how it looks, a second one and the way out.
SetCard {
    id: card
    property string open: ""
    icon: "clock"; title: T.tr("Widgets"); sub: T.tr("Clock, calendar, weather, notes and more on the desktop")
    corner: SetSwitch { name: T.tr("Widgets"); on: Widgets.on; usable: Widgets.list.length > 0; onHit: Widgets.turn() }
    Repeater {
        model: ScriptModel { values: Widgets.list; objectProp: "id" }
        Rectangle {
            id: one
            required property var modelData
            readonly property var kind: Widgets.kind(modelData.kind)
            readonly property bool open: card.open === modelData.id
            Layout.fillWidth: true; implicitHeight: inside.implicitHeight + 16; radius: 12; color: Qt.alpha(Theme.ink, .04); opacity: Widgets.on ? 1 : .55
            ColumnLayout {
                id: inside; x: 12; y: 8; width: parent.width - 20; spacing: 10
                SetLine {
                    icon: one.kind.icon; text: one.kind.name; sub: [one.kind.looks.length > 1 ? Widgets.look(one.modelData)[1] : "", Widgets.names[one.modelData.size]].filter(t => t).join(" · ")
                    SetPill { text: T.tr("Change"); Accessible.name: one.kind.name + ": " + text; on: one.open; onHit: card.open = one.open ? "" : one.modelData.id }
                    CalRound { icon: "edit-copy-symbolic"; tip: T.tr("Duplicate"); Accessible.name: one.kind.name + ": " + tip; onHit: Widgets.copy(one.modelData.id) }
                    CalRound { icon: "edit-delete-symbolic"; tip: T.tr("Remove"); Accessible.name: one.kind.name + ": " + tip; onHit: Widgets.remove(one.modelData.id) }
                }
                Loader { Layout.fillWidth: true; Layout.bottomMargin: active ? 8 : 0; active: one.open; visible: active; sourceComponent: WidgetChoices { it: one.modelData; onPick: what => Widgets.change(one.modelData.id, what) } }
            }
        }
    }
    function shell(...what) { Quickshell.execDetached(["quickshell", "ipc", "-p", Prefs.folder + "/desktop/shell.qml", "call", "ui", ...what]) }
    SetLine {
        text: Widgets.list.length ? T.tr("Move, resize and change them right on the desktop.") : T.tr("None yet"); Layout.topMargin: Widgets.list.length ? 0 : 4
        SetPill { visible: Widgets.gone !== null; text: T.tr("Undo"); onHit: Widgets.back() }
        SetPill { visible: Widgets.list.length > 0; text: T.tr("Edit widgets"); onHit: card.shell("arrange") }
        SetPill { text: T.tr("Add widget"); onHit: card.shell("toggle", "widgets") }
    }
}
