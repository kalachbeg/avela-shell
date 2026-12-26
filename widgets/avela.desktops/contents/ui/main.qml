import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.taskmanager as TaskManager
import org.kde.plasma.workspace.dbus as DBus
PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation
    TaskManager.VirtualDesktopInfo { id: vd }
    function go(i) { DBus.SessionBus.asyncCall({ service: "org.kde.KWin", path: "/KWin", iface: "org.kde.KWin", member: "setCurrentDesktop", arguments: [new DBus.int32(i + 1)], signature: "(i)" }) }
    function step(d) { const i = vd.desktopIds.indexOf(vd.currentDesktop) + d; if (i >= 0 && i < vd.desktopIds.length) go(i) }
    fullRepresentation: Item {
        Layout.minimumWidth: row.implicitWidth + 12; Layout.maximumWidth: Layout.minimumWidth; Layout.preferredWidth: Layout.minimumWidth
        WheelHandler { property int sum: 0; onWheel: e => { sum += e.angleDelta.y; while (Math.abs(sum) >= 120) { const s = sum > 0 ? 1 : -1; sum -= 120 * s; root.step(-s) } } }
        Row {
            id: row; anchors.centerIn: parent; spacing: 0
            Repeater {
                model: vd.desktopIds
                Item {
                    id: cell
                    required property var modelData
                    required property int index
                    readonly property bool on: modelData === vd.currentDesktop
                    width: dot.width + 8; height: 26
                    Rectangle {
                        id: dot; anchors.centerIn: parent
                        width: cell.on ? 26 : 8; height: 8; radius: 4; antialiasing: true
                        color: cell.on ? Kirigami.Theme.focusColor : ma.containsMouse ? Kirigami.Theme.textColor : Qt.alpha(Kirigami.Theme.textColor, .55)
                        Behavior on width { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                        Behavior on color { ColorAnimation { duration: 180 } }
                    }
                    MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.go(cell.index) }
                }
            }
        }
    }
}
