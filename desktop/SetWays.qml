import QtQuick
import QtQuick.Layouts
import "I18n.js" as T
// Two ways to the same end: a button that does it, and the command for the terminal, for those who want to learn it.
ColumnLayout {
    id: ways
    property string word           // of the button
    property bool can: true        // the button can do it here
    property bool sure: false      // it takes something away: a second click confirms
    property bool usable: true
    property bool root: true       // the password is asked for
    property string command
    property string about          // what the command says, in one or two sentences
    property bool typed: false     // the command is on show
    signal done()
    Layout.fillWidth: true; spacing: 10
    Flow {
        Layout.fillWidth: true; spacing: 8
        Loader { active: ways.can; visible: active; sourceComponent: ways.sure ? twice : once }
        SetPill { visible: ways.command !== "" && ways.can; text: T.tr("With the terminal"); on: ways.typed; onHit: ways.typed = !ways.typed }
    }
    Text { visible: ways.can && ways.root && !ways.typed; Layout.fillWidth: true; wrapMode: Text.Wrap; text: T.tr("A window then asks for your password."); color: Theme.dim; font.pixelSize: 12 }
    SetCommand { text: ways.typed || !ways.can ? ways.command : ""; hint: ways.about }
    Component { id: once; SetPill { text: ways.word; on: !ways.typed; usable: ways.usable; onHit: ways.done() } }
    Component { id: twice; SetSure { word: ways.word; usable: ways.usable; onDone: ways.done() } }
}
