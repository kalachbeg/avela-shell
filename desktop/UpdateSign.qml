import QtQuick
// Quiet: only there while updates wait or are being installed. A click opens their page.
MouseArea {
    visible: Updates.sign; width: 18; height: 26; hoverEnabled: true
    Accessible.role: Accessible.Button; Accessible.name: Updates.words; Accessible.onPressAction: Updates.open()
    onClicked: Updates.open()
    Icon { anchors.centerIn: parent; implicitSize: 18; name: "system-software-update-symbolic"; opacity: parent.containsMouse ? 1 : .8 }
    Rectangle { x: 12; y: 4; width: 7; height: 7; radius: 3.5; color: Theme.accent; SequentialAnimation on opacity { running: Updates.running; loops: Animation.Infinite; alwaysRunToEnd: true; NumberAnimation { to: .25; duration: 900 } NumberAnimation { to: 1; duration: 900 } } }
}
