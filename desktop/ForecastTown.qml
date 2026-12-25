import QtQuick
import "I18n.js" as T

// Choosing the town: the user types it and picks it from the list. The place of the computer is never looked up.
Item {
    id: f
    signal picked()
    function start() { field.text = ""; Forecast.search(""); }
    function focusField() { field.input.forceActiveFocus() }
    property int at: 0
    readonly property var list: Forecast.towns.slice(0, 4)
    onListChanged: at = 0
    function pick(i) { if (list[i]) { Forecast.choose(list[i]); field.text = ""; picked() } }
    SetField {
        id: field; width: parent.width; icon: "edit-find"; hint: T.tr("Your town"); input.maximumLength: 80
        onTextChanged: wait.restart()
        onAccepted: { if (Forecast.asked && Forecast.asked === text.trim()) f.pick(f.at); else { wait.stop(); Forecast.search(text) } }
        Keys.onDownPressed: f.at = Math.min(f.list.length - 1, f.at + 1)
        Keys.onUpPressed: f.at = Math.max(0, f.at - 1)
        Timer { id: wait; interval: 450; onTriggered: Forecast.search(field.text) }
    }
    Column {
        y: 46; width: parent.width; spacing: 4
        Repeater {
            model: f.list
            Rectangle {
                id: hit
                required property var modelData
                required property int index
                width: parent.width; height: 42; radius: 12; color: f.at === index ? Qt.alpha(Theme.fill, .32) : area.containsMouse ? Qt.alpha(Theme.ink, .1) : Qt.alpha(Theme.ink, .05); border { width: activeFocus ? 2 : 0; color: Theme.ink }
                activeFocusOnTab: true; Accessible.role: Accessible.Button; Accessible.focusable: true; Accessible.name: modelData.name + ", " + modelData.area; Accessible.onPressAction: f.pick(index)
                onActiveFocusChanged: if (activeFocus) f.at = index
                Keys.onSpacePressed: f.pick(index); Keys.onReturnPressed: f.pick(index); Keys.onEnterPressed: f.pick(index)
                Column { x: 14; width: parent.width - 28; anchors.verticalCenter: parent.verticalCenter
                    Text { width: parent.width; text: hit.modelData.name; color: Theme.ink; font.pixelSize: 13; font.weight: Font.DemiBold; elide: Text.ElideRight; textFormat: Text.PlainText }
                    Text { width: parent.width; text: hit.modelData.area; color: Theme.dim; font.pixelSize: 11; elide: Text.ElideRight; textFormat: Text.PlainText } }
                MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: f.pick(hit.index) }
            }
        }
        Text { visible: text !== ""; width: parent.width; topPadding: 6; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.Wrap; color: Theme.dim; font.pixelSize: 12
            text: Forecast.problem === "offline" ? T.tr("No network") : Forecast.problem ? T.tr("The weather service does not answer") : Forecast.asked && !f.list.length ? T.tr("No results") : "" }
    }
}
