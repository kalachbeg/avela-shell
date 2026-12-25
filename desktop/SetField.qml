import QtQuick
Rectangle {
    id: f
    property alias text: input.text
    property alias input: input
    property string hint
    property string icon
    property bool wrong: false
    signal accepted()
    implicitHeight: 36; radius: 18; color: Qt.alpha(Theme.ink, .08); border { width: input.activeFocus || wrong ? 1 : 0; color: wrong ? "#ff8a7a" : Theme.fill }
    Icon { x: 12; anchors.verticalCenter: parent.verticalCenter; implicitSize: 16; name: f.icon; visible: f.icon !== ""; opacity: .65 }
    TextInput {
        id: input
        anchors { fill: parent; leftMargin: f.icon ? 36 : 16; rightMargin: 12 } verticalAlignment: TextInput.AlignVCenter
        color: Theme.ink; font.pixelSize: 13; clip: true; selectByMouse: true; selectionColor: Theme.fill; activeFocusOnTab: true; Accessible.name: f.hint
        Keys.onReturnPressed: f.accepted(); Keys.onEnterPressed: f.accepted()
        Text { anchors.verticalCenter: parent.verticalCenter; text: f.hint; color: f.wrong ? "#ff8a7a" : Theme.dim; font.pixelSize: 13; visible: !input.text }
    }
}
