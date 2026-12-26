import QtQuick
Rectangle {
    id: pill
    property string text
    property bool on: false
    property bool choice: false      // one of several
    property bool usable: true
    signal hit()
    implicitWidth: label.implicitWidth + 28; implicitHeight: 32; radius: 16; opacity: usable ? 1 : .4; border { width: activeFocus ? 2 : on && Theme.glassy ? 1 : 0; color: activeFocus ? Theme.ink : Theme.shine }
    color: on ? Theme.fill : area.containsMouse ? Qt.alpha(Theme.ink, .18) : Qt.alpha(Theme.ink, .1)
    Behavior on color { Tint {} }
    activeFocusOnTab: usable; Accessible.role: choice ? Accessible.RadioButton : Accessible.Button; Accessible.name: text; Accessible.checkable: choice; Accessible.checked: choice && on; Accessible.focusable: usable
    Accessible.onPressAction: press()
    function press() { if (usable && !(choice && on)) hit() }
    Keys.onSpacePressed: press(); Keys.onReturnPressed: press(); Keys.onEnterPressed: press()
    Text { id: label; anchors.centerIn: parent; text: pill.text; color: pill.on ? Theme.dark : Theme.ink; font.pixelSize: 13; font.weight: Font.DemiBold; textFormat: Text.PlainText }
    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; enabled: pill.usable; cursorShape: Qt.PointingHandCursor; onClicked: pill.press() }
}
