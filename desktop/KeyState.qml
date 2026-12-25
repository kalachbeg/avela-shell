import QtQuick
import org.kde.plasma.private.keyboardindicator as Indicator
import org.kde.plasma.workspace.keyboardlayout as Keyboards

// Caps Lock and the keyboard layout in use, as KDE tells them. What is typed is never looked at.
Item {
    readonly property bool caps: lock.locked
    readonly property var all: keys.layoutsList
    readonly property string layout: all.length > 1 ? (all[keys.layout]?.displayName || all[keys.layout]?.shortName || "").trim().toUpperCase() : ""
    function next() { keys.switchToNextLayout() }
    Indicator.KeyState { id: lock; key: Qt.Key_CapsLock }
    Keyboards.KeyboardLayout { id: keys }
}
