import QtQuick
Rectangle {
    id: b
    property string text
    property bool main: false       // the one Enter presses
    property bool quiet: false      // only words
    signal hit()
    implicitWidth: label.implicitWidth + (quiet ? 28 : 44); implicitHeight: 42; radius: 21
    color: main ? (area.containsMouse ? Theme.glassy ? Qt.alpha(Theme.accent, .55) : Theme.accent : Theme.fill) : Qt.alpha(Theme.ink, area.containsMouse ? .18 : quiet ? 0 : .1); border { width: activeFocus ? 2 : main && Theme.glassy ? 1 : 0; color: main ? activeFocus ? Theme.ink : Theme.shine : Theme.accent }
    Behavior on color { Tint {} }
    activeFocusOnTab: true; Accessible.role: Accessible.Button; Accessible.name: text; Accessible.focusable: true; Accessible.onPressAction: hit()
    Keys.onSpacePressed: hit(); Keys.onReturnPressed: hit(); Keys.onEnterPressed: hit()
    Text { id: label; anchors.centerIn: parent; text: b.text; color: b.main ? Theme.dark : b.quiet ? Theme.dim : Theme.ink; font.pixelSize: 14; font.weight: Font.DemiBold; textFormat: Text.PlainText }
    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: b.hit() }
}
