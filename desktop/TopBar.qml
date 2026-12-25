import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.SystemTray
import "I18n.js" as T

PanelWindow {
    id: bar
    WlrLayershell.namespace: "avela-bar"
    anchors { top: true; left: true; right: true }
    // hidden: it waits above the screen and comes when the pointer touches the edge
    readonly property bool away: Prefs.bar === "hidden" && !over.hovered && Ui.popup === ""
    margins { top: away ? -34 : 8; left: 8; right: 8 }
    exclusiveZone: Prefs.bar === "hidden" ? 0 : 44
    implicitHeight: 36
    color: "transparent"
    SystemClock { id: clock; precision: SystemClock.Minutes }

    HoverHandler { id: over }
    Surface {
        anchors.fill: parent; opacity: bar.away ? 0 : 1
        Row {
            anchors { left: parent.left; leftMargin: 7; top: parent.top; bottom: parent.bottom }
            MouseArea {
                width: 30; height: parent.height
                onClicked: Ui.toggle("start", bar.screen)
                Icon { anchors.centerIn: parent; implicitSize: 20; name: "avela-start"; opacity: parent.pressed ? .7 : 1 }
                Rectangle { visible: Ui.popup === "start"; anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter } width: 24; height: 3; color: Theme.accent }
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
                        readonly property bool on: modelData === Windows.desktop
                        width: dot.width + 8; height: 26; hoverEnabled: true
                        onClicked: Windows.goTo(modelData)
                        Rectangle {
                            id: dot; anchors.centerIn: parent; width: cell.on ? 26 : 8; height: 8; radius: 4
                            color: cell.on ? Theme.accent : cell.containsMouse ? "#e4dacd" : "#968877"
                            Behavior on width { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                            Behavior on color { ColorAnimation { duration: 180 } }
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

        Text {
            anchors.centerIn: parent; color: Theme.ink; font.pixelSize: 15; font.weight: Font.DemiBold
            text: Qt.locale().toString(clock.date, "ddd d. MMM  · ") + Qt.locale().toString(clock.date, Qt.locale().timeFormat(Locale.ShortFormat))
        }

        Row {
            anchors { right: parent.right; rightMargin: 6; verticalCenter: parent.verticalCenter }
            spacing: 16
            Load { anchors.verticalCenter: parent.verticalCenter }
            Row {
                spacing: 9; visible: tray.count > 0
                Repeater {
                    id: tray; model: SystemTray.items
                    MouseArea {
                        id: item
                        required property var modelData
                        width: 18; height: 26; acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                        function menu() { if (modelData.hasMenu) { const p = mapToItem(null, 0, height + 8); modelData.display(bar, p.x, p.y) } }
                        onClicked: e => { if (e.button === Qt.RightButton || modelData.onlyMenu) menu(); else if (e.button === Qt.MiddleButton) modelData.secondaryActivate(); else modelData.activate() }
                        Icon { anchors.centerIn: parent; implicitSize: 18; name: item.modelData.icon }
                    }
                }
            }
            Indicators { anchors.verticalCenter: parent.verticalCenter; onOpened: Ui.toggle("control", bar.screen) }
        }
    }
}
