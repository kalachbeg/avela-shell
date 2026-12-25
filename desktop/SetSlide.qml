import QtQuick
import QtQuick.Layouts
Slide {
    id: sl
    property string name
    Layout.fillWidth: true; border { width: activeFocus ? 2 : 0; color: Theme.ink }
    activeFocusOnTab: true; Accessible.role: Accessible.Slider; Accessible.name: name + " " + Math.round(shown * 100) + "%"; Accessible.focusable: true
    function step(d) { moved(Math.max(0, Math.min(1, value + d))) }
    Accessible.onIncreaseAction: step(.05)
    Accessible.onDecreaseAction: step(-.05)
    Keys.onRightPressed: step(.05); Keys.onUpPressed: step(.05); Keys.onLeftPressed: step(-.05); Keys.onDownPressed: step(-.05)
    Keys.onSpacePressed: if (clickable) iconClicked()
}
