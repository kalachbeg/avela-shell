import QtQuick
import "I18n.js" as T

// Hello, and the one question that matters: together step by step, or all of it at once.
Column {
    id: f
    property var win: null
    readonly property bool again: win?.again ?? false
    readonly property string heading: again ? T.tr("Good to see you again") : T.tr("Hello") + (Login.fullName ? ", " + Login.fullName.split(" ")[0] : "")
    readonly property string words: again ? T.tr("Go through it as often as you like. Nothing changes before you choose it.") : T.tr("Nice to have you here. Let us set up the desktop the way you like it. Nothing can go wrong: all of it can be changed later.")
    readonly property alias start: way
    spacing: 12
    component Way: Rectangle {
        id: one
        property string icon
        property string text
        property string sub
        property bool main: false
        signal hit()
        width: f.width; height: 104; radius: 22; color: Qt.alpha(main ? Theme.accent : Theme.ink, (main ? .15 : .05) + (over.containsMouse ? .05 : 0)); border { width: activeFocus ? 2 : 1; color: activeFocus ? Theme.ink : main ? Qt.alpha(Theme.accent, .6) : Theme.line }
        Behavior on color { Tint {} }
        activeFocusOnTab: true; Accessible.role: Accessible.Button; Accessible.name: text; Accessible.description: sub; Accessible.focusable: true; Accessible.onPressAction: hit()
        Keys.onSpacePressed: hit(); Keys.onReturnPressed: hit(); Keys.onEnterPressed: hit()
        Icon { id: pic; x: 20; anchors.verticalCenter: parent.verticalCenter; implicitSize: 48; name: one.icon }
        Column {
            anchors { left: pic.right; leftMargin: 18; right: go.left; rightMargin: 12; verticalCenter: parent.verticalCenter } spacing: 4
            Text { width: parent.width; text: one.text; color: Theme.ink; font.pixelSize: 17; font.weight: Font.DemiBold; elide: Text.ElideRight; textFormat: Text.PlainText }
            Text { width: parent.width; text: one.sub; color: Theme.dim; font.pixelSize: 13; lineHeight: 1.15; wrapMode: Text.Wrap; textFormat: Text.PlainText }
        }
        Icon { id: go; anchors { right: parent.right; rightMargin: 20; verticalCenter: parent.verticalCenter } implicitSize: 18; name: "go-next-symbolic"; opacity: .7 }
        MouseArea { id: over; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: one.hit() }
    }
    Way { id: way; main: true; icon: "preferences-desktop-theme"; text: T.tr("Choose step by step"); sub: T.tr("%1 small steps, about two minutes. You see every change at once.").replace("%1", (f.win?.last ?? 7) - 1); onHit: f.win.go(1) }
    Way { icon: "emblem-checked"; text: T.tr("Use what we recommend"); sub: f.again ? T.tr("Sets colours, icons, bar and dock back. You can undo it on the next page.") : T.tr("One click and all of it is done."); onHit: f.win.recommend() }
}
