import QtQuick
import QtQuick.Layouts
// Pills of which one is on; they go to a second row when there is no room.
Flow {
    id: ch
    property var model: []      // [value, text]
    property var value
    signal pick(var v)
    spacing: 6
    // the width of all of them in one row
    readonly property real whole: { let w = -spacing; for (let i = 0; i < all.count; i++) w += (all.itemAt(i)?.implicitWidth ?? 0) + spacing; return Math.max(0, w) }
    Layout.preferredWidth: whole
    Repeater { id: all; model: ch.model; SetPill { required property var modelData; choice: true; text: modelData[1]; on: ch.value === modelData[0]; onHit: ch.pick(modelData[0]) } }
}
