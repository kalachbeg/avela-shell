import QtQuick
import QtQuick.Controls as QQC
Rectangle {
    id: b
    property string icon
    property string tip
    property bool armed: false
    signal hit()
    width: 36; height: 36; radius: width / 2; color: armed ? Theme.fill : area.containsMouse ? Qt.alpha(Theme.ink, .2) : Qt.alpha(Theme.ink, .12); border { width: armed && Theme.glassy ? 1 : 0; color: Theme.shine }
    Accessible.role: Accessible.Button; Accessible.name: tip
    Icon { anchors.centerIn: parent; implicitSize: 18; name: b.icon; dark: b.armed }
    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: b.hit() }
    QQC.ToolTip.text: tip; QQC.ToolTip.visible: area.containsMouse && tip !== ""; QQC.ToolTip.delay: 600
}
