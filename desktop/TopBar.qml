import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.SystemTray
import "I18n.js" as T

PanelWindow {
    id: bar
    WlrLayershell.namespace: "dock"
    BackgroundEffect.blurRegion: Region { item: Theme.sheer ? face : null; radius: Theme.radius; bottomLeftRadius: face.open && face.from < Theme.radius ? 0 : Theme.radius; bottomRightRadius: face.open && face.to > face.width - Theme.radius ? 0 : Theme.radius }
    anchors { top: true; left: true; right: true }
    // hidden: it waits above the screen and comes when the pointer touches the edge
    readonly property bool away: Prefs.bar === "hidden" && !over.hovered && (Ui.popup === "" || Ui.bare)
    margins { top: away ? -34 : 8; left: 8; right: 8 }
    exclusiveZone: Prefs.bar === "hidden" ? 0 : 44
    implicitHeight: 36
    color: "transparent"
    SystemClock { id: clock; precision: SystemClock.Minutes }

    // where the buttons are, for the panels that hang from them
    function span(item) { const x = item.mapToItem(null, 0, 0).x + margins.left; return [x, x + item.width] }
    function spot(name) { return name === "system" ? sign : name === "history" ? middle : states }
    Component.onCompleted: Ui.bars = Object.assign({}, Ui.bars, { [screen.name]: bar })
    Component.onDestruction: if (Ui.bars[screen?.name] === bar) delete Ui.bars[screen.name]
    readonly property var hung: Ui.hung && !Ui.hung.bare && Ui.hung.win.screen === screen ? Ui.hung.form : null
    HoverHandler { id: over }
    Connections { target: Ui.drawn ? null : face.Window.window; function onFrameSwapped() { Ui.drawn = true } }
    Edge {
        id: face; anchors.fill: parent; place: Qt.point(bar.margins.left, bar.margins.top); opacity: bar.away ? 0 : 1; from: bar.hung ? bar.hung.gapFrom - bar.margins.left : 0; to: bar.hung ? bar.hung.gapTo - bar.margins.left : 0
        Row {
            anchors { left: parent.left; leftMargin: 7; top: parent.top; bottom: parent.bottom }
            MouseArea {
                id: sign; width: 30; height: parent.height
                Accessible.role: Accessible.Button; Accessible.name: T.tr("System"); Accessible.onPressAction: Ui.toggle("system", bar.screen)
                onClicked: Ui.toggle("system", bar.screen, sign)
                Icon { anchors.centerIn: parent; implicitSize: 20; name: "avela-start"; opacity: parent.pressed ? .7 : 1 }
            }
            Item { width: 10; height: 1 }
            Row {
                anchors.verticalCenter: parent.verticalCenter
                WheelHandler { property int sum: 0; onWheel: e => { sum += e.angleDelta.y; while (Math.abs(sum) >= 120) { const s = sum > 0 ? 1 : -1; sum -= 120 * s; Windows.step(-s) } } }
                Repeater {
                    model: Windows.desktops
                    MouseArea {
                        id: cell
                        required property var modelData
                        readonly property bool on: modelData.id === Windows.desktop?.id
                        width: dot.width + 8; height: 26; hoverEnabled: true
                        onClicked: Windows.goTo(modelData)
                        Rectangle {
                            id: dot; anchors.centerIn: parent; width: cell.on ? 26 : 8; height: 8; radius: 4
                            color: cell.on ? Theme.accent : cell.containsMouse ? Theme.ink : Theme.soft
                            Behavior on width { Glide {} }
                            Behavior on color { Tint {} }
                        }
                    }
                }
            }
            Item { width: 18; height: 1 }
            Text {
                anchors.verticalCenter: parent.verticalCenter; width: Math.min(implicitWidth, 260); elide: Text.ElideRight; textFormat: Text.PlainText
                text: Windows.activeName || T.tr("Desktop"); color: Theme.ink; font.pixelSize: 13; font.weight: Font.DemiBold
            }
        }

        MouseArea {
            id: middle; anchors.centerIn: parent; width: time.implicitWidth + 24; height: parent.height; hoverEnabled: true
            Accessible.role: Accessible.Button; Accessible.name: time.text; Accessible.onPressAction: Ui.toggle("history", bar.screen)
            onClicked: Ui.toggle("history", bar.screen, middle)
            Rectangle { anchors { fill: parent; topMargin: 7; bottomMargin: 7 } radius: height / 2; color: Theme.ink; opacity: Ui.popup === "history" ? .16 : parent.containsMouse ? .09 : 0; Behavior on opacity { Glide { duration: Theme.quick } } }
        }
        Text {
            id: time
            anchors.centerIn: parent; color: Theme.ink; font.pixelSize: 15; font.weight: Font.DemiBold
            text: Qt.locale().toString(clock.date, "ddd d. MMM  · ") + Qt.locale().toString(clock.date, Qt.locale().timeFormat(Locale.ShortFormat))
        }
        ForecastSign { anchors { left: time.right; leftMargin: 20; verticalCenter: time.verticalCenter } onHit: Ui.toggle("history", bar.screen, middle) }

        Row {
            anchors { right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter }
            spacing: 16
            FocusRing { id: focusing; anchors.verticalCenter: parent.verticalCenter; onClicked: Ui.toggle("control", bar.screen, focusing) }
            Load { anchors.verticalCenter: parent.verticalCenter }
            ChargeSigns { id: charging; anchors.verticalCenter: parent.verticalCenter; onClicked: Ui.toggle("control", bar.screen, charging) }
            UpdateSign { anchors.verticalCenter: parent.verticalCenter }
            Row {
                anchors.verticalCenter: parent.verticalCenter; spacing: 9; visible: tray.count > 0
                Repeater {
                    id: tray; model: SystemTray.items
                    MouseArea {
                        id: item
                        required property var modelData
                        readonly property var own: Unread.of(modelData)
                        width: 18 + (waits.visible ? 5 + waits.implicitWidth : 0); height: 26; acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                        function menu() { if (modelData.hasMenu) { Ui.menu(modelData, mapToItem(null, width / 2, 0).x + 8, bar.screen) } }
                        onClicked: e => { if (e.button === Qt.RightButton || modelData.onlyMenu) menu(); else if (e.button === Qt.MiddleButton) modelData.secondaryActivate(); else modelData.activate() }
                        Accessible.role: Accessible.Button; Accessible.name: (modelData.tooltipTitle || modelData.title || modelData.id) + (waits.visible && !/\d/.test(modelData.tooltipTitle) ? " (" + waits.text + ")" : ""); Accessible.onPressAction: modelData.onlyMenu ? menu() : modelData.activate()
                        Icon { anchors.verticalCenter: parent.verticalCenter; implicitSize: 18; name: item.own?.sign ?? item.modelData.icon }
                        Text { id: waits; visible: text !== ""; anchors { right: parent.right; verticalCenter: parent.verticalCenter } text: item.own?.count || ""; color: Theme.ink; font { pixelSize: 12; weight: Font.DemiBold; features: ({ "tnum": 1 }) } }
                    }
                }
            }
            Indicators { id: states; anchors.verticalCenter: parent.verticalCenter; onOpened: Ui.toggle("control", bar.screen, states) }
        }
    }
}
