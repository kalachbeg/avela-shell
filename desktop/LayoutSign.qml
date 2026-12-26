import QtQuick
import Quickshell
import "I18n.js" as T

// The keyboard in use, only there when there are several. A click takes the next one, the right button opens their settings.
MouseArea {
    id: root
    readonly property var all: Hotkeys.layouts
    readonly property var now: all[Hotkeys.layout] ?? null
    // two kinds of the same language get a number
    function letters(i) { const n = all[i][0].toUpperCase().slice(0, 4), same = all.map((l, k) => k).filter(k => all[k][0].toUpperCase().slice(0, 4) === n); return same.length > 1 ? n + (same.indexOf(i) + 1) : n }
    visible: all.length > 1 && now !== null
    implicitWidth: wide.width + 12; implicitHeight: 36; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.RightButton
    onClicked: e => { if (e.button === Qt.RightButton) Quickshell.execDetached([Prefs.folder + "/bin/avela", "settings", "input"]); else next() }
    function next() { Quickshell.execDetached(["busctl", "--user", "call", "org.kde.keyboard", "/Layouts", "org.kde.KeyboardLayouts", "switchToNextLayout"]) }
    Accessible.role: Accessible.Button; Accessible.name: T.tr("Keyboard") + ": " + (now?.[1] ?? ""); Accessible.onPressAction: next()
    Rectangle { anchors { fill: parent; topMargin: 7; bottomMargin: 7 } radius: height / 2; color: Theme.ink; opacity: root.containsMouse ? .09 : 0; Behavior on opacity { Glide { duration: Theme.quick } } }
    // as wide as the widest, so that nothing beside it moves
    Item { id: wide; anchors.centerIn: parent; width: childrenRect.width; height: 16; Repeater { model: root.all.length; Text { required property int index; opacity: 0; text: root.letters(index); font: word.font } } }
    Text { id: word; anchors.centerIn: parent; text: root.now ? root.letters(Hotkeys.layout) : ""; color: Theme.ink; font { pixelSize: 12; weight: Font.DemiBold } }
}
