import QtQuick
import QtQuick.Layouts
import Quickshell
import "I18n.js" as T
// A command for the terminal: to copy, or typed into one that opens.
ColumnLayout {
    id: cmd
    property string text
    property string hint: T.tr("Type this in a terminal, it asks for your password:")
    visible: text !== ""; Layout.fillWidth: true; spacing: 8
    Text { visible: cmd.hint !== ""; Layout.fillWidth: true; wrapMode: Text.Wrap; text: cmd.hint; textFormat: Text.PlainText; color: Theme.dim; font.pixelSize: 12; lineHeight: 1.15 }
    Rectangle {
        Layout.fillWidth: true; implicitHeight: Math.max(48, line.implicitHeight + 24); radius: 14; color: Qt.alpha(Theme.ink, .06)
        TextEdit { id: line; anchors { left: parent.left; leftMargin: 16; right: ways.left; rightMargin: 12; verticalCenter: parent.verticalCenter } readOnly: true; selectByMouse: true; wrapMode: TextEdit.Wrap; textFormat: TextEdit.PlainText; text: cmd.text; color: Theme.ink; selectionColor: Theme.fill; font { family: "monospace"; pixelSize: 13 } Accessible.name: text }
        Row {
            id: ways; spacing: 6; anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
            SetPill { id: copy; property bool did: false; text: did ? T.tr("Copied") : T.tr("Copy"); on: did; onHit: { Quickshell.clipboardText = cmd.text; did = true; back.restart() }
                Timer { id: back; interval: 1800; onTriggered: copy.did = false } }
            SetPill { text: T.tr("Open in a terminal"); onHit: Quickshell.execDetached(["python3", "-I", Prefs.folder + "/session/terminal.py", "type", cmd.text, T.tr("The command is already typed. Enter runs it.")]) }
        }
    }
}
