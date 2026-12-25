import QtQuick
import QtQuick.Layouts
import "I18n.js" as T

// Ready sets of colours, each as a small window that wears them.
GridLayout {
    id: f
    columns: 3; columnSpacing: 10; rowSpacing: 10; uniformCellWidths: true
    Repeater {
        model: Colours.st.sets ?? []
        SetTile {
            id: ready
            required property var modelData
            readonly property var c: modelData.shown
            readonly property color ground: Qt.tint("#171614", Qt.alpha(c.surface, .2))
            group: T.tr("Ready sets"); text: T.tr(modelData.name); on: Colours.st.set === modelData.name; onHit: Colours.pickSet(modelData); tall: 78
            Rectangle {
                anchors.fill: parent; gradient: Gradient { orientation: Gradient.Horizontal; GradientStop { position: 0; color: Qt.alpha(ready.modelData.accent, .34) } GradientStop { position: 1; color: Qt.alpha(ready.c.icons ?? ready.modelData.accent, .2) } }
                Rectangle {
                    anchors { left: parent.left; leftMargin: 14; right: parent.right; rightMargin: 14; top: parent.top; topMargin: 12; bottom: parent.bottom; bottomMargin: -10 } radius: 9; color: ready.ground; border { width: 1; color: Qt.alpha(ready.c.text, .14) }
                    Column { x: 10; y: 10; spacing: 7
                        Rectangle { width: 26; height: 8; radius: 4; color: ready.modelData.accent }
                        Repeater { model: [30, 22, 34]; Rectangle { required property int modelData; width: modelData; height: 4; radius: 2; color: ready.c.text; opacity: .75 } } }
                    Row { x: 56; y: 12; spacing: 7
                        Repeater { model: [ready.c.folders, ready.c.icons ?? ready.modelData.accent]; Item { required property string modelData; width: 27; height: 22
                            Rectangle { width: 13; height: 8; radius: 3; color: Qt.darker(parent.modelData, 1.25) } Rectangle { y: 4; width: 27; height: 18; radius: 4; color: parent.modelData } } } }
                    Rectangle { x: 56; y: 42; width: parent.width - 66; height: 30; radius: 5; color: Qt.darker(ready.ground, 1.5); Text { x: 7; y: 3; text: "› _"; color: ready.c.terminal; font.pixelSize: 11; font.weight: Font.Bold } }
                }
            }
        }
    }
}
