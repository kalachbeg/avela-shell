import QtQuick
import Quickshell
import Quickshell.Wayland
import "I18n.js" as T

// Opened by the clock, a board of cards: today and the weather, the month and the chosen day, the notifications of this session.
PanelWindow {
    id: win
    visible: Ui.popup === "history"
    screen: Ui.screen ?? Quickshell.screens[0]
    WlrLayershell.namespace: "on-screen-display"
    BackgroundEffect.blurRegion: Region { item: Theme.sheer ? board : null; radius: Theme.radius }
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    onVisibleChanged: if (visible) {
        Cal.look(); weather.setting = false; if (!Colours.st.palette?.length) Colours.refresh()
        list.positionViewAtBeginning(); come.restart()
        if (edit) editor.focusTitle(); else { month.go(today); month.forceActiveFocus() }      // a click outside does not throw away what is being written
    }
    SystemClock { id: clock; precision: SystemClock.Minutes }
    readonly property var here: Qt.locale()
    readonly property string today: Cal.iso(clock.date)      // Cal also starts the reminders with the session
    property bool edit: false
    onTodayChanged: if (!visible) month.go(today); else Cal.look()
    function when(d) { return Cal.iso(d) === today ? here.toString(d, here.timeFormat(Locale.ShortFormat)) : here.toString(d, "ddd d. MMM") }
    function change(entry, words) { edit = true; editor.open(entry, month.chosen, words) }
    function done(day) { edit = false; month.forceActiveFocus(); if (day) month.go(day) }

    MouseArea { anchors.fill: parent; onClicked: Ui.close() }
    Item {
        id: keys; anchors.fill: parent
        Keys.onPressed: e => {
            if (e.key === Qt.Key_Escape) { if (win.edit) win.done(""); else if (weather.back()) month.forceActiveFocus(); else Ui.close() }
            else if (e.key === Qt.Key_PageUp) month.turn(-1)
            else if (e.key === Qt.Key_PageDown) month.turn(1)
            else return
            e.accepted = true
        }
        Surface {
            id: board
            // on a small screen the whole board gets smaller
            scale: Math.min(1, (win.width - 16) / width, (win.height - 60) / height); transformOrigin: Item.Top
            anchors.horizontalCenter: parent.horizontalCenter; y: 52; width: 1044; height: 656
            MouseArea { anchors.fill: parent }
            property real shown: 1
            NumberAnimation { id: come; target: board; property: "shown"; from: 0; to: 1; duration: 260 }
            function soft(n) { const t = Math.max(0, Math.min(1, (shown * 260 - n * 35) / 190)); return 1 - Math.pow(1 - t, 3) }      // the columns come one after the other

            Item {
                x: 18; y: 18 + 10 * (1 - board.soft(0)); width: 292; height: 620; opacity: board.soft(0)
                CalToday { width: parent.width; height: 146; now: clock.date; onOpened: day => month.pick(day) }
                ForecastCard { id: weather; y: 160; width: parent.width; height: 460 }
            }
            Item {
                x: 324; y: 18 + 10 * (1 - board.soft(1)); width: 344; height: 620; opacity: board.soft(1)
                CalMonth { id: month; width: parent.width; today: win.today; onTyped: letter => { if (!win.edit) list2.type(letter) } onPicked: day => { if (win.edit) editor.pick(day) } }
                CalDay { id: list2; y: month.height + 14; width: parent.width; height: parent.height - y; day: month.chosen; onDetails: title => win.change(null, title); onOpened: entry => win.change(entry, "") }
            }
            Item {
                x: 682; y: 18 + 10 * (1 - board.soft(2)); width: 344; height: 620; opacity: board.soft(2)
                Item {
                    anchors.fill: parent; visible: opacity > 0; enabled: !win.edit; opacity: win.edit ? 0 : 1; Behavior on opacity { NumberAnimation { duration: 130 } }
                    CalCard {
                        width: parent.width; height: parent.height - 72
                        Text { x: 18; y: 10; height: 30; verticalAlignment: Text.AlignVCenter; text: T.tr("Notifications"); color: Theme.ink; font.pixelSize: 15; font.weight: Font.DemiBold }
                        CalChip { anchors { right: parent.right; rightMargin: 12 } y: 12; visible: list.count > 0; text: T.tr("Clear all"); onHit: { month.forceActiveFocus(); HistoryLog.clear() } }
                        Column {
                            anchors.centerIn: parent; visible: list.count === 0; spacing: 8
                            SystemMascot { anchors.horizontalCenter: parent.horizontalCenter; mood: Mascot.mood; awake: win.visible && list.count === 0 }
                            Text { text: T.tr("No notifications"); color: Theme.soft; font.pixelSize: 13 }
                        }
                        ListView {
                            id: list; anchors { fill: parent; topMargin: 48; leftMargin: 12; rightMargin: 12; bottomMargin: 12 } clip: true; spacing: 6; boundsBehavior: Flickable.StopAtBounds
                            model: ScriptModel { values: HistoryLog.list; objectProp: "key" }
                            displaced: Transition { NumberAnimation { property: "y"; duration: 180; easing.type: Easing.OutCubic } }
                            delegate: Rectangle {
                                id: card
                                required property var modelData
                                required property int index
                                width: list.width; height: body.implicitHeight + 24; radius: 12; color: Qt.alpha(Theme.ink, over.hovered ? .11 : .07)
                                Accessible.role: Accessible.ListItem; Accessible.name: [modelData.app, modelData.title, modelData.text].filter(t => t).join(", "); Accessible.focusable: true
                                activeFocusOnTab: true; border { width: activeFocus ? 2 : 0; color: Theme.ink } onActiveFocusChanged: if (activeFocus) list.positionViewAtIndex(index, ListView.Contain)
                                Keys.onDeletePressed: HistoryLog.remove(modelData.key)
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
                    Rectangle {     // the same tile as in the control panel
                        id: quiet
                        readonly property bool on: Prefs.quiet
                        function press() { Prefs.set("quiet", !on) }
                        anchors.bottom: parent.bottom; width: parent.width; height: 58; radius: 16; color: on ? Theme.fill : Qt.alpha(Theme.ink, .12); border { width: activeFocus ? 2 : 0; color: Theme.ink }
                        Behavior on color { ColorAnimation { duration: 140 } }
                        activeFocusOnTab: true; Keys.onSpacePressed: press(); Keys.onReturnPressed: press()
                        Accessible.role: Accessible.CheckBox; Accessible.name: T.tr("Do not disturb"); Accessible.focusable: true; Accessible.checkable: true; Accessible.checked: on; Accessible.onPressAction: press()
                        Rectangle { anchors.fill: parent; radius: 16; color: Theme.ink; opacity: area.containsMouse ? .06 : 0 }
                        Icon { id: bell; x: 14; anchors.verticalCenter: parent.verticalCenter; implicitSize: 22; name: quiet.on ? "notification-disabled-symbolic" : "notification-inactive-symbolic"; dark: quiet.on }
                        Column {
                            anchors { left: bell.right; leftMargin: 11; right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
                            Text { width: parent.width; text: T.tr("Do not disturb"); color: quiet.on ? Theme.dark : Theme.ink; font.pixelSize: 13; font.weight: Font.DemiBold; elide: Text.ElideRight }
                            Text { width: parent.width; text: quiet.on ? T.tr("On") : T.tr("Off"); color: quiet.on ? "#3b3027" : Theme.dim; font.pixelSize: 11; elide: Text.ElideRight }
                        }
                        MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: quiet.press() }
                    }
                }
                CalEdit {
                    id: editor; width: parent.width; height: parent.height; x: win.edit ? 0 : 18; visible: opacity > 0; enabled: win.edit; opacity: win.edit ? 1 : 0; onClosed: day => win.done(day)
                    Behavior on x { NumberAnimation { duration: 190; easing.type: Easing.OutCubic } } Behavior on opacity { NumberAnimation { duration: 150 } }
                }
            }
        }
    }
}
