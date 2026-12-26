import QtQuick
// A small round button that the keyboard reaches too.
Round {
    id: b
    width: 30; height: 30; activeFocusOnTab: visible && enabled; border { width: activeFocus ? 2 : 0; color: Theme.ink }
    Accessible.focusable: true; Accessible.onPressAction: hit()
    Keys.onSpacePressed: hit(); Keys.onReturnPressed: hit(); Keys.onEnterPressed: hit()
}
