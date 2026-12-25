import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.SystemTray
import "I18n.js" as T

PanelWindow {
    id: bar
    WlrLayershell.namespace: "avela-bar"
    anchors { top: true; left: true; right: true }
    margins { top: 6; left: 8; right: 8 }
    implicitHeight: 36
    color: "transparent"
    SystemClock { id: clock; precision: SystemClock.Minutes }

    Rectangle {
        anchors.fill: parent; radius: height / 2; color: Theme.surface

        Row {
            anchors { left: parent.left; leftMargin: 10; verticalCenter: parent.verticalCenter }
            spacing: 10
            MouseArea {
                width: 26; height: 26; anchors.verticalCenter: parent.verticalCenter
                onClicked: Ui.toggle("start", bar.screen)
                Icon { anchors.centerIn: parent; implicitSize: 20; name: "avela-start" }
            }
            Row {
                anchors.verticalCenter: parent.verticalCenter
                WheelHandler { property int sum: 0; onWheel: e => { sum += e.angleDelta.y; while (Math.abs(sum) >= 120) { const s = sum > 0 ? 1 : -1; sum -= 120 * s; Windows.step(-s) } } }
                Repeater {
                    model: Windows.desktops
                    MouseArea {
                        id: cell
                        required property var modelData
                        required property int index
                        readonly property bool on: modelData === Windows.desktop
                        width: dot.width + 8; height: 26; hoverEnabled: true
                        onClicked: Windows.goTo(modelData)
                        Rectangle {
                            id: dot; anchors.centerIn: parent; width: cell.on ? 26 : 8; height: 8; radius: 4
                            color: cell.on ? Theme.accent : cell.containsMouse ? "#e4dacd" : "#968877"
                            Behavior on width { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                        }
                    }
                }
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter; width: Math.min(implicitWidth, 260); elide: Text.ElideRight; textFormat: Text.PlainText
                text: Windows.activeName || T.tr("Desktop"); color: Theme.ink; font.pixelSize: 13; font.weight: Font.DemiBold
            }
        }

        Text {
            anchors.centerIn: parent; color: Theme.ink; font.pixelSize: 13; font.weight: Font.DemiBold
            text: Qt.locale().toString(clock.date, "ddd d. MMM  ·  ") + Qt.locale().toString(clock.date, Locale.ShortFormat).split(" ").pop()
        }

        Row {
            anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
            spacing: 10
            Repeater {
                model: SystemTray.items
                MouseArea {
                    id: item
                    required property var modelData
                    width: 20; height: 26; acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                    function menu() { if (modelData.hasMenu) { const p = mapToItem(null, 0, height + 8); modelData.display(bar, p.x, p.y) } }
                    onClicked: e => { if (e.button === Qt.RightButton || modelData.onlyMenu) menu(); else if (e.button === Qt.MiddleButton) modelData.secondaryActivate(); else modelData.activate() }
                    Icon { anchors.centerIn: parent; implicitSize: 18; name: item.modelData.icon }
                }
            }
        }
    }
}
