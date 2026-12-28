import QtQuick

// One icon of the dock. A small sign below it tells that the program is open: a dot for each window, three at most, and the
// first one becomes a line in your colour while the program is in front. Under the pointer there is a dot in your colour, also for one that is closed.
MouseArea {
    id: b
    property string icon
    property string name
    property string tip: name          // stands above it when the pointer rests on it
    property bool open: false
    property bool active: false
    property int count: 1      // open windows
    property int waits: 0      // messages that nobody has read, in a small round at the upper right
    property bool starting: false      // jumps until its window is there
    property bool fresh: false         // came later than the dock: grows into its place
    property bool gone: false          // is leaving
    property bool big: false           // drawn finer, because it may grow
    property real near: 0              // 0 to 1: how much it grows now
    property bool movable: false       // held for a moment, or pulled, it comes along with the pointer
    property bool carried: false
    property bool spent: false         // this press was a move and no click
    property real from: 0
    signal lift()
    signal carry(real x)
    signal drop(bool here)
    function take() { hold.stop(); tell.stop(); told = false; spent = true; lift() }
    Timer { id: hold; interval: 380; onTriggered: if (b.pressed) b.take() }
    onPressed: e => { spent = false; from = e.x; if (movable && e.button === Qt.LeftButton) hold.restart() }
    onPositionChanged: e => { if (!movable || !(pressedButtons & Qt.LeftButton)) return; if (!spent && Math.abs(e.x - from) > 10) take(); if (carried) carry(e.x) }
    onReleased: { hold.stop(); if (carried) drop(true) }
    onCanceled: { hold.stop(); if (carried) drop(false) }
    preventStealing: movable
    signal hit()
    signal middle()
    signal menu()
    width: 60; height: 52; enabled: !gone; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
    onClicked: e => { tell.stop(); told = false; if (spent && e.button === Qt.LeftButton) return; if (e.button === Qt.MiddleButton) middle(); else if (e.button === Qt.RightButton) menu(); else hit() }
    onDoubleClicked: e => e.accepted = true      // the habit from the desktop: the second one must not take back what the first one did
    Accessible.role: Accessible.Button; Accessible.name: waits ? name + " (" + waits + ")" : name; Accessible.onPressAction: hit()
    property bool told: false
    onContainsMouseChanged: { told = false; if (containsMouse) tell.restart(); else tell.stop() }
    Timer { id: tell; interval: 450; onTriggered: b.told = true }
    Rectangle {
        visible: opacity > 0; opacity: b.told && b.tip !== "" && Ui.popup === "" ? 1 : 0; Behavior on opacity { NumberAnimation { duration: Theme.ms(120) } }
        anchors.horizontalCenter: parent.horizontalCenter; y: -38; width: Math.ceil(said.implicitWidth) + 22; height: 28; radius: 10; color: Qt.alpha(Theme.base, .96); border { width: 1; color: Theme.line }
        Text { id: said; anchors.centerIn: parent; text: b.tip; textFormat: Text.PlainText; color: Theme.ink; font.pixelSize: 12 }
    }
    property real there: 1
    Behavior on there { id: soft; NumberAnimation { duration: Theme.ms(220); easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.glide } }
    Component.onCompleted: if (fresh && Theme.pace) { soft.enabled = false; there = 0; soft.enabled = true; there = 1 }
    onGoneChanged: there = gone ? 0 : 1
    // at rest the drawing made for this size, sharp to the pixel; the finer one squeezed into it had ragged lines. It stays below until the finer one has taken over
    Loader { active: b.big; anchors { centerIn: parent; verticalCenterOffset: pic.anchors.verticalCenterOffset } sourceComponent: Icon { implicitSize: 30; name: b.icon; visible: pic.fine < 1; scale: pic.scale * pic.implicitSize / 30; opacity: b.there } }
    Icon {
        id: pic
        readonly property real fine: b.big ? Math.min(1, b.near * 5) : 1
        property real jump: 0
        property real push: b.carried ? 1.18 : b.pressed ? .92 : b.containsMouse && !b.big ? 1.1 : 1
        readonly property real grown: 1 + .55 * b.near      // upwards, its foot stays where it is
        anchors { centerIn: parent; verticalCenterOffset: -2 - 15 * (grown - 1) - jump } implicitSize: b.big ? 48 : 30; name: b.icon
        scale: 30 / implicitSize * grown * push * (.4 + .6 * b.there); opacity: b.there * fine
        Behavior on push { NumberAnimation { duration: Theme.ms(140); easing.type: Easing.OutCubic } }
        SequentialAnimation on jump {
            running: b.starting && Theme.pace > 0; loops: Animation.Infinite; alwaysRunToEnd: true
            NumberAnimation { to: 24; duration: Math.max(80, Theme.ms(300)); easing.type: Easing.OutQuad }
            NumberAnimation { to: 0; duration: Math.max(80, Theme.ms(300)); easing.type: Easing.InQuad }
        }
    }
    Rectangle {
        visible: b.waits > 0; opacity: b.there; x: b.width / 2 + 15 * pic.grown - width / 2 - 1; y: b.height / 2 + pic.anchors.verticalCenterOffset - 15 * pic.grown - 5
        width: Math.max(17, number.implicitWidth + 9); height: 17; radius: 8.5; color: Theme.solid; border { width: 1.5; color: Theme.base }
        Text { id: number; anchors.centerIn: parent; text: b.waits > 99 ? "99+" : b.waits; color: Theme.dark; font { pixelSize: 10; weight: Font.Bold; features: ({ "tnum": 1 }) } }
    }
    Row {
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 5 } spacing: 3
        Repeater {
            model: b.open ? Math.max(1, Math.min(3, b.count)) : 1
            Rectangle {
                required property int index
                readonly property bool line: b.active && index === 0
                readonly property bool under: b.containsMouse && !b.carried
                width: line ? 16 : 4; height: 4; radius: 2; opacity: b.open || under ? 1 : 0; scale: opacity ? 1 : .2
                color: line || under ? Theme.accent : Qt.alpha(Theme.ink, .5)
                Behavior on opacity { NumberAnimation { duration: Theme.ms(140) } }
                Behavior on scale { NumberAnimation { duration: Theme.ms(180); easing.type: Easing.OutCubic } }
                Behavior on width { NumberAnimation { duration: Theme.ms(200); easing.type: Easing.OutCubic } }
                Behavior on color { ColorAnimation { duration: Theme.ms(200) } }
            }
        }
    }
}
