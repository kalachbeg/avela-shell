import QtQuick
// The small pill of the control panel, for the keyboard too. "choice": one of several, else a button.
Chip {
    id: chip
    property bool choice: false
    activeFocusOnTab: visible && enabled; border { width: activeFocus ? 2 : 0; color: Theme.ink }
    Accessible.role: choice ? Accessible.RadioButton : Accessible.Button; Accessible.checkable: choice; Accessible.focusable: true; Accessible.onPressAction: press()
    function press() { if (!on) hit() }
    Keys.onSpacePressed: press(); Keys.onReturnPressed: press(); Keys.onEnterPressed: press()
}
