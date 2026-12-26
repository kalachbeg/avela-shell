import QtQuick
import QtQuick.Layouts
Slide {
    id: sl
    property string name
    Layout.fillWidth: true; border { width: activeFocus ? 2 : 0; color: Theme.ink }
    activeFocusOnTab: true; Accessible.role: Accessible.Slider; Accessible.name: name + " " + label; Accessible.focusable: true
    function step(d) { moved(Math.max(0, Math.min(1, value + d))) }
    Accessible.onIncreaseAction: step(by)
    Accessible.onDecreaseAction: step(-by)
    Keys.onRightPressed: step(by); Keys.onUpPressed: step(by); Keys.onLeftPressed: step(-by); Keys.onDownPressed: step(-by)
    Keys.onSpacePressed: if (clickable) iconClicked()
}
