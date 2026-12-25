import QtQuick
import Quickshell
import Quickshell.Wayland
import "I18n.js" as T

// Opened by the clock: the month on the left, the notifications of this session on the right.
PanelWindow {
    id: win
    visible: Ui.popup === "history"
    screen: Ui.screen ?? Quickshell.screens[0]
    WlrLayershell.namespace: "avela-history"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    onVisibleChanged: if (visible) { home(); list.positionViewAtBeginning(); keys.forceActiveFocus() }
    SystemClock { id: clock; precision: SystemClock.Minutes; enabled: win.visible }

    readonly property var here: Qt.locale()
    readonly property string today: clock.date.toDateString()
    property date month: new Date()      // the first day of the month on show
    function home() { const d = new Date(); month = new Date(d.getFullYear(), d.getMonth(), 1) }
    function turn(n) { month = new Date(month.getFullYear(), month.getMonth() + n, 1) }
    function big(s) { return s.charAt(0).toLocaleUpperCase(here.name.replace("_", "-")) + s.slice(1) }
    function when(d) { return d.toDateString() === today ? here.toString(d, here.timeFormat(Locale.ShortFormat)) : here.toString(d, "ddd d. MMM") }

    MouseArea { anchors.fill: parent; onClicked: Ui.close() }
    Item {
        id: keys; focus: true
        Keys.onPressed: e => {
            let ok = true
            if (e.key === Qt.Key_Escape) Ui.close()
            else if (e.key === Qt.Key_Left || e.key === Qt.Key_PageUp) win.turn(-1)
            else if (e.key === Qt.Key_Right || e.key === Qt.Key_PageDown) win.turn(1)
            else if (e.key === Qt.Key_Home) win.home()
            else if (e.key === Qt.Key_Down) list.flick(0, -900)
            else if (e.key === Qt.Key_Up) list.flick(0, 900)
            else ok = false
            e.accepted = ok
        }
    }
    Surface {
        anchors.horizontalCenter: parent.horizontalCenter; y: 52; width: 713; height: Math.min(left.height + 44, win.height - 112)
        MouseArea { anchors.fill: parent }
        Column {
            id: left; x: 22; y: 22; width: 280; spacing: 10
            Item {
                width: parent.width; height: 30
                Text { x: 8; anchors.verticalCenter: parent.verticalCenter; text: win.big(win.here.standaloneMonthName(win.month.getMonth())) + " " + win.month.getFullYear(); color: Theme.ink; font.pixelSize: 15; font.weight: Font.DemiBold
                    MouseArea { anchors.fill: parent; onClicked: win.home() } }
                Row { anchors.right: parent.right; spacing: 4
                    Round { width: 30; height: 30; icon: "go-previous-symbolic"; tip: T.tr("Previous"); onHit: win.turn(-1) }
                    Round { width: 30; height: 30; icon: "go-next-symbolic"; tip: T.tr("Next"); onHit: win.turn(1) } }
            }
            Grid {
                columns: 7
                WheelHandler { property int sum: 0; onWheel: e => { sum += e.angleDelta.y; if (Math.abs(sum) >= 120) { win.turn(sum > 0 ? -1 : 1); sum = 0 } } }
                Repeater { model: 7; Text { required property int index; width: 40; height: 26; text: win.here.dayName((win.here.firstDayOfWeek + index) % 7, Locale.ShortFormat).slice(0, 3); color: Theme.soft; font.pixelSize: 11; font.weight: Font.DemiBold; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter } }
                Repeater {
                    model: 42
                    Item {
                        id: day
                        required property int index
                        readonly property date date: new Date(win.month.getFullYear(), win.month.getMonth(), 1 + index - (win.month.getDay() - win.here.firstDayOfWeek + 7) % 7)
                        readonly property bool now: date.toDateString() === win.today
                        width: 40; height: 36
                        Accessible.role: Accessible.StaticText; Accessible.name: win.here.toString(date, Locale.LongFormat)
                        Rectangle { visible: day.now; anchors.centerIn: parent; width: 32; height: 32; radius: 16; color: Theme.fill }
                        Text { anchors.centerIn: parent; text: day.date.getDate(); color: day.now ? Theme.dark : Theme.ink; opacity: day.now || day.date.getMonth() === win.month.getMonth() ? 1 : .35; font.pixelSize: 13; font.weight: day.now ? Font.DemiBold : Font.Normal; font.features: { "tnum": 1 } }
                    }
                }
            }
            Rectangle {     // the same tile as in the control panel
                id: quiet
                readonly property bool on: Prefs.quiet
                width: parent.width; height: 58; radius: 16; color: on ? Theme.fill : Qt.alpha(Theme.ink, .12)
                Behavior on color { ColorAnimation { duration: 140 } }
                Accessible.role: Accessible.CheckBox; Accessible.name: T.tr("Do not disturb"); Accessible.checkable: true; Accessible.checked: on; Accessible.onPressAction: Prefs.set("quiet", !on)
                Rectangle { anchors.fill: parent; radius: 16; color: "#ffffff"; opacity: area.containsMouse ? .06 : 0 }
                Icon { id: bell; x: 14; anchors.verticalCenter: parent.verticalCenter; implicitSize: 22; name: quiet.on ? "notification-disabled-symbolic" : "notification-inactive-symbolic"; dark: quiet.on }
                Column {
                    anchors { left: bell.right; leftMargin: 11; right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
                    Text { width: parent.width; text: T.tr("Do not disturb"); color: quiet.on ? Theme.dark : Theme.ink; font.pixelSize: 13; font.weight: Font.DemiBold; elide: Text.ElideRight }
                    Text { width: parent.width; text: quiet.on ? T.tr("On") : T.tr("Off"); color: quiet.on ? "#3b3027" : Theme.dim; font.pixelSize: 11; elide: Text.ElideRight }
                }
                MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: Prefs.set("quiet", !quiet.on) }
            }
        }
        Rectangle { x: 324; anchors { top: parent.top; bottom: parent.bottom; topMargin: 22; bottomMargin: 22 } width: 1; color: Theme.line }
        Item {
            anchors { left: parent.left; leftMargin: 347; right: parent.right; rightMargin: 22; top: parent.top; topMargin: 22; bottom: parent.bottom; bottomMargin: 22 }
            Item {
                id: head; width: parent.width; height: 30
                Text { x: 8; anchors.verticalCenter: parent.verticalCenter; text: T.tr("Notifications"); color: Theme.ink; font.pixelSize: 15; font.weight: Font.DemiBold }
                Chip { anchors { right: parent.right; verticalCenter: parent.verticalCenter } visible: list.count > 0; text: T.tr("Clear all"); onHit: HistoryLog.clear(); Accessible.role: Accessible.Button; Accessible.onPressAction: HistoryLog.clear() }
            }
            Text { anchors.centerIn: parent; visible: list.count === 0; text: T.tr("No notifications"); color: Theme.soft; font.pixelSize: 14 }
            ListView {
                id: list; anchors { left: parent.left; right: parent.right; top: head.bottom; topMargin: 10; bottom: parent.bottom } clip: true; spacing: 8; boundsBehavior: Flickable.StopAtBounds
                model: ScriptModel { values: HistoryLog.list; objectProp: "key" }
                displaced: Transition { NumberAnimation { property: "y"; duration: 180; easing.type: Easing.OutCubic } }
                delegate: Rectangle {
                    id: card
                    required property var modelData
                    width: list.width; height: body.implicitHeight + 24; radius: 16; color: Qt.alpha(Theme.ink, .12)
                    Accessible.role: Accessible.ListItem; Accessible.name: [modelData.app, modelData.title, modelData.text].filter(t => t).join(", ")
                    HoverHandler { id: over }
                    Icon { id: pic; x: 12; y: 12; implicitSize: 32; name: card.modelData.icon; fallback: "dialog-information" }
                    Column {
                        id: body; anchors { left: pic.right; leftMargin: 12; right: parent.right; rightMargin: 14; top: parent.top; topMargin: 12 } spacing: 3
                        Text { width: parent.width - 26; text: (card.modelData.app ? card.modelData.app + "  ·  " : "") + win.when(card.modelData.time); color: Theme.dim; font.pixelSize: 11; elide: Text.ElideMiddle; textFormat: Text.PlainText }
                        Text { width: parent.width; text: card.modelData.title; color: Theme.ink; font.pixelSize: 13; font.weight: Font.DemiBold; elide: Text.ElideRight; textFormat: Text.PlainText }
                        Text { width: parent.width; visible: text !== ""; text: card.modelData.text; color: Theme.soft; font.pixelSize: 12; wrapMode: Text.Wrap; maximumLineCount: 4; elide: Text.ElideRight; textFormat: Text.PlainText }
                    }
                    MouseArea {
                        id: x; anchors { right: parent.right; top: parent.top; margins: 6 } width: 26; height: 26; hoverEnabled: true; onClicked: HistoryLog.remove(card.modelData.key)
                        Accessible.role: Accessible.Button; Accessible.name: T.tr("Remove") + ": " + card.modelData.title; Accessible.onPressAction: HistoryLog.remove(card.modelData.key)
                        Rectangle { anchors.fill: parent; radius: 13; color: Theme.ink; opacity: x.containsMouse ? .12 : 0 }
                        Icon { anchors.centerIn: parent; implicitSize: 14; name: "window-close-symbolic"; opacity: x.containsMouse ? 1 : over.hovered ? .75 : .4 }
                    }
                }
            }
        }
    }
}
