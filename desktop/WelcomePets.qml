import QtQuick
import QtQuick.Layouts
import "I18n.js" as T

// A little animal on the dock, or none. The settings know more: several of them, other places, their toys.
ColumnLayout {
    id: f
    readonly property bool any: [Animals.dock, Animals.bar, Animals.hang].some(l => l.length)
    property string last: "cat"
    function none() { last = Animals.dock[0] ?? last; for (const p of ["dock", "bar", "hang"]) if (Animals[p].length) Animals.set(p, []) }
    spacing: 14
    SetChoice { Layout.fillWidth: true; model: [[false, T.tr("No, thank you")], [true, T.tr("Yes, please")]]; value: f.any; onPick: v => { if (v) Animals.set("dock", [f.last]); else f.none() } }
    component Head: Text { color: Theme.dim; font.pixelSize: 13; font.weight: Font.DemiBold; Accessible.role: Accessible.Heading; Accessible.name: text }
    component Kinds: GridLayout {
        id: kinds; property var list: []; property string group
        width: parent.width; columns: 4; rowSpacing: 8; columnSpacing: 8; uniformCellWidths: true
        Repeater { model: kinds.list; SetTile {
            id: one; required property var modelData
            group: kinds.group; text: modelData[1]; brief: true; tall: 54; on: Animals.dock.includes(modelData[0]); onHit: Animals.set("dock", [modelData[0]])
            Pet { anchors { horizontalCenter: parent.horizontalCenter; horizontalCenterOffset: 3; bottom: parent.bottom; bottomMargin: 2 } kind: one.modelData[0]; sample: true; k: 2 }
        } }
    }
    WelcomeScroll {
        Layout.fillWidth: true; Layout.fillHeight: true; tall: all.implicitHeight
        opacity: f.any ? 1 : .7; Behavior on opacity { Glide {} }
        Column {
            id: all; width: parent.width; spacing: 8
            Head { text: T.tr("Cats") }
            Kinds { list: Animals.cats; group: T.tr("Cats") }
            Head { topPadding: 6; text: T.tr("Other animals") }
            Kinds { list: Animals.others; group: T.tr("Other animals") }
        }
    }
}
