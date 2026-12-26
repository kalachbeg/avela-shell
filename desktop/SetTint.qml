import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import "I18n.js" as T

// One of our own pictures in another colour. It is made when it is chosen, by color/tint.py.
SetCard {
    id: card
    signal chosen(string file)
    readonly property string asked: make.running ? make.colour : Picture.colour
    icon: "preferences-desktop-color"; title: T.tr("Colour of the picture"); sub: T.tr("Skin and lamplight stay as they are. The colours of the desktop can follow.")
    function pick(name) { if (make.running || name === Picture.colour) return; make.colour = name; make.running = true }
    Process {
        id: make; property string colour: "own"
        command: ["python3", "-I", Prefs.folder + "/color/tint.py", Picture.file, colour]
        stdout: StdioCollector { onStreamFinished: { const f = text.trim(); if (f) card.chosen(f) } }
    }
    Flow {
        Layout.fillWidth: true; spacing: 12
        Repeater {
            model: [["own", T.tr("Original"), "transparent"], ["rose", T.tr("Rose"), "#e0678f"], ["orange", T.tr("Orange"), "#e58a4a"], ["gold", T.tr("Gold"), "#d3a83c"], ["green", T.tr("Green"), "#62ab5e"], ["teal", T.tr("Teal"), "#35a9a6"], ["blue", T.tr("Blue"), "#4d92dc"], ["violet", T.tr("Violet"), "#9a7be0"], ["grey", T.tr("Grey"), "#8f8f96"]]
            Item {
                id: one; required property var modelData
                readonly property bool on: card.asked === modelData[0]
                width: 62; height: 60; activeFocusOnTab: true
                Accessible.role: Accessible.RadioButton; Accessible.name: card.title + ", " + modelData[1]; Accessible.checkable: true; Accessible.checked: on; Accessible.focusable: true; Accessible.onPressAction: card.pick(modelData[0])
                Keys.onSpacePressed: card.pick(modelData[0]); Keys.onReturnPressed: card.pick(modelData[0]); Keys.onEnterPressed: card.pick(modelData[0])
                Rectangle { anchors.horizontalCenter: parent.horizontalCenter; y: 0; width: 40; height: 40; radius: 20; color: "transparent"; border { width: one.on || one.activeFocus ? 2 : 0; color: one.activeFocus ? Theme.ink : Theme.accent } }
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter; y: 4; width: 32; height: 32; radius: 16; color: one.modelData[2]; border { width: one.modelData[0] === "own" ? 1 : 0; color: Theme.dim } scale: over.containsMouse ? 1.08 : 1; Behavior on scale { Glide { duration: Theme.quick } }
                    opacity: make.running && one.on ? .5 : 1
                    Icon { visible: one.modelData[0] === "own"; anchors.centerIn: parent; implicitSize: 16; name: "edit-undo-symbolic" }
                }
                Text { anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom } text: one.modelData[1]; color: one.on ? Theme.ink : Theme.dim; font.pixelSize: 11 }
                MouseArea { id: over; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: card.pick(one.modelData[0]) }
            }
        }
    }
}
