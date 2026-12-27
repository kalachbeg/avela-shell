import QtQuick
import QtQuick.Effects
import Quickshell.Widgets
// A one-coloured sign in the colour of the text beside it, whatever the widget stands on.
Item {
    id: it
    property string name
    property color color: Theme.ink
    property real size: 16
    implicitWidth: size; implicitHeight: size
    Icon { id: icon; anchors.fill: parent; name: it.name; layer.enabled: true; layer.effect: MultiEffect { brightness: 1; colorization: 1; colorizationColor: it.color } }
}
