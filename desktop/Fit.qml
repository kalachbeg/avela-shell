import QtQuick
// Draws what is in it at its natural size and then makes it as large as the room allows.
Item {
    id: it
    default property alias content: one.data
    property real most: 99
    property int side: Qt.AlignHCenter
    readonly property Item body: one.children[0] ?? null
    readonly property real k: body ? Math.min(most, width / Math.max(1, body.implicitWidth), height / Math.max(1, body.implicitHeight)) : 1
    Item {
        id: one; width: it.body?.implicitWidth ?? 0; height: it.body?.implicitHeight ?? 0; scale: it.k; transformOrigin: Item.TopLeft
        x: it.side === Qt.AlignLeft ? 0 : (it.width - width * it.k) / 2; y: (it.height - height * it.k) / 2
    }
}
