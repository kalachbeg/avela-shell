import QtQuick
Rectangle {
    id: bar
    property string icon
    property real value: 0
    property bool muted: false
    property bool clickable: false
    property bool soft: false      // one of several below a main one
    property real by: .05      // one step
    property string label: Math.round(shown * 100) + "%"
    readonly property bool held: drag.pressed
    signal moved(real v)
    signal iconClicked()
    readonly property real shown: drag.pressed && !drag.onIcon ? drag.v : value
    property real eased: shown      // where the bar stands: at the finger at once, else it glides
    Behavior on eased { enabled: !drag.pressed; Glide { duration: Theme.quick } }
    implicitHeight: 36; radius: 12; color: Qt.alpha(Theme.ink, .12)
    Rectangle { height: parent.height; radius: 12; width: Math.max(36, parent.width * Math.min(1, bar.eased)); color: bar.muted ? Qt.alpha(Theme.ink, .3) : bar.soft ? Theme.glassy ? Qt.alpha(Theme.accent, .22) : Qt.alpha(Theme.fill, .45) : Theme.fill; border { width: Theme.glassy && !bar.muted ? 1 : 0; color: Theme.shine } }
    Icon { visible: bar.icon !== ""; x: 10; anchors.verticalCenter: parent.verticalCenter; implicitSize: 18; name: bar.icon; dark: !bar.muted && !bar.soft }
    Text { anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter } text: bar.label; color: bar.shown > .88 && !bar.muted && !bar.soft ? Theme.dark : Theme.ink; font.pixelSize: 12; font.features: { "tnum": 1 } }
    MouseArea {
        id: drag; anchors.fill: parent; preventStealing: true
        property real v: 0; property int sum: 0; property bool onIcon: false
        function at(x) { return Math.max(0, Math.min(1, x / width)) }
        onPressed: e => { onIcon = bar.clickable && e.x < 34; v = onIcon ? bar.value : at(e.x); if (!onIcon) bar.moved(v) }
        onPositionChanged: e => { if (!onIcon) { v = at(e.x); bar.moved(v) } }
        onReleased: if (onIcon) bar.iconClicked()
        onWheel: e => { sum += e.angleDelta.y; const n = Math.trunc(sum / 120); if (n) { sum -= n * 120; bar.moved(Math.max(0, Math.min(1, bar.value + n * bar.by))) } }
    }
}
