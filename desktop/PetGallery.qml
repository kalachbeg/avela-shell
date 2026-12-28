import QtQuick
import QtQuick.Layouts
import "I18n.js" as T

// All the figures, moving; a click takes one. The settings and the first start show it.
GridLayout {
    id: all
    signal picked(string name)
    property bool large: false
    property bool signs: false      // the signs of the systems instead of the little figures
    property int most: 99
    rowSpacing: 10; columnSpacing: 10; uniformCellWidths: true
    columns: Math.max(2, Math.floor((width + 10) / 128))
    Repeater {
        model: Pets.list.filter(f => !!f.sign === all.signs).slice(0, all.most)
        SetTile {
            id: one; required property var modelData
            group: T.tr("Figure"); text: modelData.title; brief: true; tall: 84; on: Pets.greeting === "pet" && Pets.figure === modelData.name; onHit: { Pets.set("figure", modelData.name); all.picked(modelData.name) }
            Rectangle { anchors.fill: parent; color: Pets.st.ground ?? Theme.base }
            PetFigure { anchors { fill: parent; margins: 6 } name: one.modelData.name; large: all.large; moving: true; font: Pets.st.font ?? "monospace"; at: one.modelData.name.length * 5 }
        }
    }
}
