import QtQuick
import QtQuick.Layouts
import Quickshell
import "I18n.js" as T
// The same as a command, for whoever switched it on under "Command line". While that is off, nothing is made here.
Loader {
    id: same
    property string command
    active: Prefs.commands && command !== ""; visible: active; Layout.fillWidth: true
    sourceComponent: Item {
        id: it; property bool did: false
        implicitHeight: 20
        function copy() { Quickshell.clipboardText = same.command; did = true; back.restart() }
        Timer { id: back; interval: 1800; onTriggered: it.did = false }
        Rectangle {
            width: Math.min(it.width, words.implicitWidth + 16); height: 20; x: -8; radius: 8; color: over.containsMouse ? Qt.alpha(Theme.ink, .08) : "transparent"; border { width: activeFocus ? 2 : 0; color: Theme.ink }
            activeFocusOnTab: true; Accessible.role: Accessible.Button; Accessible.name: T.tr("Copy the command") + ": " + same.command; Accessible.focusable: true; Accessible.onPressAction: it.copy()
            Keys.onSpacePressed: it.copy(); Keys.onReturnPressed: it.copy(); Keys.onEnterPressed: it.copy()
            Text { id: words; x: 8; width: Math.min(implicitWidth, it.width - 16); anchors.verticalCenter: parent.verticalCenter; elide: Text.ElideRight; textFormat: Text.PlainText; text: "> " + same.command + (it.did ? "   " + T.tr("Copied") : ""); color: Theme.dim; font { family: "monospace"; pixelSize: 12 } }
            MouseArea { id: over; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: it.copy() }
        }
    }
}
