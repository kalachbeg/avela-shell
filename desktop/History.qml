import QtQuick
import Quickshell
import Quickshell.Wayland
import "I18n.js" as T

// Opened by the clock, a board of cards: today and the weather, the month and the chosen day, the notifications of this session.
PanelWindow {
    id: win
    Pop { id: pop; win: win; name: "history"; form: board; onOpened: win.start() }
    visible: pop.there
    WlrLayershell.namespace: "utility"
    BackgroundEffect.blurRegion: board.region
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: pop.on ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    mask: pop.mask
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    function start() {
        Cal.look(); weather.setting = false; if (!Colours.st.palette?.length) Colours.refresh()
        list.positionViewAtBeginning()
        if (edit) editor.focusTitle(); else { month.go(today); month.forceActiveFocus() }      // a click outside does not throw away what is being written
    }
    SystemClock { id: clock; precision: SystemClock.Minutes }
    readonly property var here: T.here()
    readonly property string today: Cal.iso(clock.date)
    property bool edit: false
    onTodayChanged: if (!pop.on) month.go(today); else Cal.look()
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
        Joined {
            id: board; color: pop.tone
            // on a small screen everything on the board gets smaller
            readonly property real fit: Math.min(1, (win.width - 16) / 1044, (win.height - y - 8) / 656)
            x: Math.round((win.width - width) / 2); y: pop.edge + 12; width: Math.round(1044 * fit); height: Math.round(656 * fit)
            edge: pop.edge; first: pop.first; last: pop.last; from: pop.from[0]; to: pop.from[1]; part: pop.shown
            MouseArea { anchors.fill: parent }
            function late(n) { return Math.max(0, Math.min(1, (pop.shown - n * .12) / (1 - n * .12))) }      // the columns come one after the other

            Item {
                width: 1044; height: 656; scale: board.fit; transformOrigin: Item.TopLeft
            Item {
                x: 18; y: 18 + 10 * (1 - board.late(0)); width: 292; height: 620; opacity: board.late(0)
                CalToday { width: parent.width; height: 146; now: clock.date; onOpened: day => month.pick(day) }
                ForecastCard { id: weather; y: 160; width: parent.width; height: 460 }
            }
            Item {
                x: 324; y: 18 + 10 * (1 - board.late(1)); width: 344; height: 620; opacity: board.late(1)
                CalMonth { id: month; width: parent.width; today: win.today; onTyped: letter => { if (!win.edit) list2.type(letter) } onPicked: day => { if (win.edit) editor.pick(day) } }
                CalDay { id: list2; y: month.height + 14; width: parent.width; height: parent.height - y; day: month.chosen; onDetails: title => win.change(null, title); onOpened: entry => win.change(entry, "") }
            }
            Item {
                x: 682; y: 18 + 10 * (1 - board.late(2)); width: 344; height: 620; opacity: board.late(2)
                Item {
                    anchors.fill: parent; visible: opacity > 0; enabled: !win.edit; opacity: win.edit ? 0 : 1; Behavior on opacity { Glide { duration: Theme.quick } }
                    CalCard {
                        width: parent.width; height: parent.height - 72
                        Text { x: 18; y: 10; height: 30; verticalAlignment: Text.AlignVCenter; text: T.tr("Notifications"); color: Theme.ink; font.pixelSize: 15; font.weight: Font.DemiBold }
                        CalChip { anchors { right: parent.right; rightMargin: 12 } y: 12; visible: list.count > 0; text: T.tr("Clear all"); onHit: { month.forceActiveFocus(); HistoryLog.clear() } }
                        Column {
                            anchors.centerIn: parent; visible: list.count === 0; spacing: 8
                            SystemFace { anchors.horizontalCenter: parent.horizontalCenter; mood: Mood.mood; awake: win.visible && list.count === 0 }
                            Text { text: T.tr("No notifications"); color: Theme.soft; font.pixelSize: 13 }
                        }
                        ListView {
                            id: list; anchors { fill: parent; topMargin: 48; leftMargin: 12; rightMargin: 12; bottomMargin: 12 } clip: true; spacing: 6; boundsBehavior: Flickable.StopAtBounds
                            model: ScriptModel { values: HistoryLog.list; objectProp: "key" }
                            removeDisplaced: Transition { Glide { property: "y" } }      // only when one goes: a new card is on top at once, and the others would still lie under it
                            delegate: Rectangle {
                                id: card
                                required property var modelData
                                required property int index
                                width: list.width; height: body.implicitHeight + 24; radius: 12; color: Qt.alpha(Theme.ink, over.hovered ? .11 : .07)
                                Accessible.role: Accessible.ListItem; Accessible.name: [modelData.app, modelData.title, modelData.text].filter(t => t).join(", "); Accessible.focusable: true
                                activeFocusOnTab: true; border { width: activeFocus ? 2 : Theme.glassy ? 1 : 0; color: activeFocus ? Theme.ink : Theme.shine } onActiveFocusChanged: if (activeFocus) list.positionViewAtIndex(index, ListView.Contain)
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
                        anchors.bottom: parent.bottom; width: parent.width; height: 58; radius: 16; color: on ? Theme.fill : Qt.alpha(Theme.ink, .12); border { width: activeFocus ? 2 : on && Theme.glassy ? 1 : 0; color: activeFocus ? Theme.ink : Theme.shine }
                        Behavior on color { Tint {} }
                        activeFocusOnTab: true; Keys.onSpacePressed: press(); Keys.onReturnPressed: press()
                        Accessible.role: Accessible.CheckBox; Accessible.name: T.tr("Do not disturb"); Accessible.focusable: true; Accessible.checkable: true; Accessible.checked: on; Accessible.onPressAction: press()
                        Rectangle { anchors.fill: parent; radius: 16; color: Theme.ink; opacity: area.containsMouse ? .06 : 0 }
                        Icon { id: bell; x: 14; anchors.verticalCenter: parent.verticalCenter; implicitSize: 22; name: quiet.on ? "notification-disabled-symbolic" : "notification-inactive-symbolic"; dark: quiet.on }
                        Column {
                            anchors { left: bell.right; leftMargin: 11; right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
                            Text { width: parent.width; text: T.tr("Do not disturb"); color: quiet.on ? Theme.dark : Theme.ink; font.pixelSize: 13; font.weight: Font.DemiBold; elide: Text.ElideRight }
                            Text { width: parent.width; text: quiet.on ? T.tr("On") : T.tr("Off"); color: quiet.on ? Qt.alpha(Theme.dark, .8) : Theme.dim; font.pixelSize: 11; elide: Text.ElideRight }
                        }
                        MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: quiet.press() }
                    }
                }
                CalEdit {
                    id: editor; width: parent.width; height: parent.height; x: win.edit ? 0 : 18; visible: opacity > 0; enabled: win.edit; opacity: win.edit ? 1 : 0; onClosed: day => win.done(day)
                    Behavior on x { Glide {} } Behavior on opacity { Glide { duration: Theme.quick } }
                }
            }
            }
        }
    }
}
