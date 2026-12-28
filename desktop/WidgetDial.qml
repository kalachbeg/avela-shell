import QtQuick
// A small round clock: light by day, dark by night.
Rectangle {
    id: d
    property var time: null
    property color ink: Theme.ink
    property color tint: Theme.accent
    property color paper: Theme.base
    readonly property bool day: !!time && time.getHours() >= 6 && time.getHours() < 18
    readonly property color pen: day ? paper : ink
    height: width; radius: width / 2; color: day ? Qt.alpha(ink, .92) : Qt.alpha(ink, .1); border { width: day ? 0 : 1; color: Qt.alpha(ink, .2) } antialiasing: true
    Repeater { model: 12; Rectangle { required property int index; width: Math.max(1, d.width * (index % 3 ? .014 : .022)); height: d.width * (index % 3 ? .035 : .06); radius: width / 2; color: d.pen; opacity: index % 3 ? .45 : .9; antialiasing: true; x: (d.width - width) / 2; y: d.width * .055; transform: Rotation { origin { x: width / 2; y: d.width * .445 } angle: index * 30 } } }
    component Hand: Rectangle { property real turn; property real reach; width: d.width * .042; height: d.width * reach; radius: width / 2; antialiasing: true; color: d.pen; x: (d.width - width) / 2; y: d.width / 2 - height + width / 2; transform: Rotation { origin { x: width / 2; y: height - width / 2 } angle: turn } }
    Hand { visible: !!d.time; turn: d.time ? d.time.getHours() % 12 * 30 + d.time.getMinutes() / 2 : 0; reach: .26 }
    Hand { visible: !!d.time; turn: d.time ? d.time.getMinutes() * 6 : 0; reach: .37; color: d.day ? Qt.tint(d.pen, Qt.alpha(d.tint, .55)) : d.tint }
    Rectangle { anchors.centerIn: parent; width: d.width * .075; height: width; radius: width / 2; color: d.pen }
}
