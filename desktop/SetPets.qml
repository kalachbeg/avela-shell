import QtQuick
import QtQuick.Layouts
import "I18n.js" as T

// The little animals: a click lets one out, another one calls it back.
SetCard {
    id: card
    icon: "avela-start"; title: T.tr("Little animals"); sub: T.tr("They play, walk and sleep on the dock or in the top bar. Click one to stroke it, or its toy to throw it.")
    component Yard: ColumnLayout {
        id: yard
        property string place
        property string text
        Layout.fillWidth: true; spacing: 8
        SetLine { text: yard.text; sub: Pets[yard.place].map(Pets.name).join(", ") || T.tr("Nobody yet") }
        Flow {
            Layout.fillWidth: true; spacing: 8
            Repeater {
                model: Pets.all
                Rectangle {
                    id: one; required property var modelData
                    readonly property bool on: Pets[yard.place].includes(modelData[0])
                    width: 84; height: 72; radius: 14; color: on ? Qt.alpha(Theme.accent, .15) : Qt.alpha(Theme.ink, over.containsMouse ? .09 : .04); border { width: on || activeFocus ? 2 : 1; color: activeFocus ? Theme.ink : on ? Theme.accent : Theme.line }
                    Behavior on color { Tint {} }
                    activeFocusOnTab: true; Accessible.role: Accessible.CheckBox; Accessible.name: yard.text + ", " + modelData[1]; Accessible.checkable: true; Accessible.checked: on; Accessible.focusable: true; Accessible.onPressAction: hit()
                    function hit() { Pets.turn(yard.place, modelData[0]) }
                    Keys.onSpacePressed: hit(); Keys.onReturnPressed: hit(); Keys.onEnterPressed: hit()
                    Pet { anchors.horizontalCenter: parent.horizontalCenter; anchors.horizontalCenterOffset: 14; y: 2; kind: one.modelData[0]; sample: true; k: 2 }
                    Text { anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 6 } text: one.modelData[1]; color: Theme.ink; font.pixelSize: 11 }
                    MouseArea { id: over; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: one.hit() }
                }
            }
        }
    }
    Yard { place: "dock"; text: T.tr("On the dock") }
    SetLine { visible: Pets.dock.length > 0; text: T.tr("Size"); SetChoice { model: [["", T.tr("Medium")], ["large", T.tr("Large")]]; value: Pets.large ? "large" : ""; onPick: v => Pets.set("large", v === "large") } }
    Yard { place: "bar"; text: T.tr("In the top bar") }
    SetLine { visible: Pets.dock.length + Pets.bar.length > 0; text: T.tr("Toys"); sub: T.tr("Each has something of its own to play with"); SetSwitch { name: T.tr("Toys"); on: Pets.toys; onHit: Pets.set("toys", !on) } }
}
