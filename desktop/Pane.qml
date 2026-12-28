import QtQuick

// A pane of glass in your colour, for what the pointer rests on or what is in front: full above, clear below, with a fine bright edge.
// "lit" is how much of it is seen; without "bare" a quiet ground stays when it is not lit.
Item {
    id: pane
    property real lit: 0
    property real radius: 10
    property bool bare: false
    readonly property real full: Theme.bright(Theme.accent) > .32 ? .38 : .68      // white words have to stay readable on a bright colour
    property real now: lit
    Behavior on now { NumberAnimation { duration: Theme.ms(140) } }
    Rectangle { anchors.fill: parent; radius: pane.radius; visible: !pane.bare && pane.now < 1; opacity: 1 - pane.now; color: Qt.alpha(Theme.ink, .05) }
    Rectangle {
        anchors.fill: parent; radius: pane.radius; visible: pane.now > 0; opacity: pane.now; border { width: 1; color: Qt.alpha(Theme.accent, Theme.light ? .8 : .85) }
        gradient: Gradient { GradientStop { position: 0; color: Qt.alpha(Theme.accent, Theme.light ? .4 : pane.full) } GradientStop { position: 1; color: Qt.alpha(Theme.accent, Theme.light ? .1 : .2) } }
    }
}
