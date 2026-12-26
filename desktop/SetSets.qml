import QtQuick
import QtQuick.Layouts
import "I18n.js" as T

// The ways to mix the present colours, each as a small window that wears them.
GridLayout {
    id: f
    property bool brief: false      // for little room
    columns: 5; columnSpacing: brief ? 8 : 10; rowSpacing: 10; uniformCellWidths: true
    Repeater {
        model: [["natural", "Natural"], ["calm", "Soft"], ["vivid", "Vivid"], ["dark", "Dark"], ["two", "Two colours"]]
        SetTile {
            id: way
            required property var modelData
            readonly property var c: Colours.looks[modelData[0]] ?? null
            readonly property color ground: c?.surface ?? Theme.base
            group: T.tr("Colours"); text: T.tr(modelData[1]); on: Colours.st.tones === modelData[0]; onHit: Colours.mix(modelData[0]); brief: f.brief; tall: Math.round(width * (f.brief ? .62 : .58)); opacity: c ? 1 : .4; enabled: c !== null
            Rectangle {
                id: pic
                readonly property real u: width / 125
                anchors.fill: parent; color: way.ground
                Image { anchors.fill: parent; visible: Colours.matching; source: Colours.matching ? Picture.source : ""; sourceSize: Qt.size(320, 0); fillMode: Image.PreserveAspectCrop; asynchronous: true }
                Rectangle { anchors.fill: parent; visible: !Colours.matching; gradient: Gradient { orientation: Gradient.Horizontal; GradientStop { position: 0; color: Qt.alpha(way.c?.accent ?? "#888", .5) } GradientStop { position: 1; color: Qt.alpha(way.c?.folders ?? "#888", .3) } } }
                Rectangle {
                    x: 11 * pic.u; y: 11 * pic.u; width: parent.width - 2 * x; height: parent.height; radius: 7 * pic.u; color: way.ground; border { width: 1; color: Qt.alpha(way.c?.text ?? "#fff", .16) }
                    Rectangle { x: 9 * pic.u; y: 10 * pic.u; width: 11 * pic.u; height: 7 * pic.u; radius: 2 * pic.u; color: Qt.darker(way.c?.folders ?? "#888", 1.3) }
                    Rectangle { x: 9 * pic.u; y: 13 * pic.u; width: 25 * pic.u; height: 16 * pic.u; radius: 3 * pic.u; color: way.c?.folders ?? "#888" }
                    Rectangle { x: 41 * pic.u; y: 10 * pic.u; width: 19 * pic.u; height: 19 * pic.u; radius: 5 * pic.u; color: way.c?.icons ?? "#888" }
                    Rectangle { anchors { right: parent.right; rightMargin: 9 * pic.u } y: 11 * pic.u; width: 24 * pic.u; height: 10 * pic.u; radius: height / 2; color: way.c?.accent ?? "#888" }
                    Rectangle {
                        x: 9 * pic.u; y: 35 * pic.u; width: parent.width - 18 * pic.u; height: 40 * pic.u; radius: 4 * pic.u; color: Theme.deep(way.ground, 1.45)
                        Text { x: 6 * pic.u; y: 3 * pic.u; text: "› _"; color: way.c?.terminal ?? "#fff"; font.pixelSize: Math.max(8, 11 * pic.u); font.weight: Font.Bold }
                        Rectangle { x: 27 * pic.u; y: 9 * pic.u; width: 40 * pic.u; height: 3 * pic.u; radius: height / 2; color: way.c?.text ?? "#fff"; opacity: .55 }
                    }
                }
            }
        }
    }
}
