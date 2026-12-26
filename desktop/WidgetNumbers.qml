import QtQuick

// What the widgets for the system and for batteries share: one to four values as rings or as bars.
Item {
    id: it
    required property var of            // the widget
    property var values: []             // { name, icon, value, note, text, hot, charging }; three in the square: { short } too
    readonly property bool rings: of.look === "rings"
    readonly property bool wide: of.size !== "s"
    readonly property int count: values.length
    anchors.fill: parent
    function tone(v) { return v.hot ? Theme.alarm(of.back) : of.tint }

    component Bolt: Icon { implicitSize: 14; name: "battery-full-charging-symbolic" }

    // ---- rings: one is large, up to four share the square; in the wide form they stand in a row
    Grid {
        id: grid
        visible: it.rings; anchors.centerIn: parent; columns: it.wide ? 4 : it.count > 1 ? 2 : 1
        readonly property real one: it.wide ? (it.width - 28) / Math.max(it.count, 3) : it.count > 1 ? (it.width - 24) / 2 : it.width - 36
        readonly property real tall: it.wide ? it.height - 20 : it.count > 1 ? (it.height - 24) / 2 : it.height - 30
        horizontalItemAlignment: Grid.AlignHCenter
        Repeater {
            model: it.rings ? it.values : []
            Item {
                id: r
                required property var modelData
                required property int index
                width: grid.one; height: grid.tall
                WidgetRing {
                    id: ring; anchors.horizontalCenter: parent.horizontalCenter; width: Math.min(parent.width - 14, parent.height - (it.count === 1 && !it.wide ? 34 : 23)); value: r.modelData.value; ink: it.of.ink; tint: it.tone(r.modelData)
                    Icon { anchors.centerIn: parent; implicitSize: Math.round(ring.width * .4); name: r.modelData.icon }
                }
                Text { id: value; anchors { horizontalCenter: parent.horizontalCenter; top: ring.bottom; topMargin: it.count === 1 && !it.wide ? 8 : 4 } text: r.modelData.text; color: it.of.ink; font.pixelSize: it.count === 1 && !it.wide ? 19 : 13; font.weight: Font.DemiBold; font.features: { "tnum": 1 } }
                Bolt { visible: r.modelData.charging === true; anchors { left: value.right; leftMargin: 2; verticalCenter: value.verticalCenter } }
                Accessible.role: Accessible.StaticText; Accessible.name: r.modelData.name + " " + r.modelData.text
            }
        }
    }

    // ---- bars
    Column {
        visible: !it.rings; anchors { left: parent.left; right: parent.right; leftMargin: 18; rightMargin: 18; verticalCenter: parent.verticalCenter }
        spacing: it.count > 3 ? 11 : it.wide ? 20 : 18
        Repeater {
            model: it.rings ? [] : it.values
            Item {
                id: b
                required property var modelData
                width: parent.width; height: it.count > 3 ? 36 : it.wide ? 40 : 38
                Accessible.role: Accessible.StaticText; Accessible.name: b.modelData.name + " " + b.modelData.text
                Icon { id: sign; visible: it.wide; implicitSize: 28; name: b.modelData.icon; anchors.verticalCenter: parent.verticalCenter }
                Item {
                    x: it.wide ? 42 : 0; width: parent.width - x; height: parent.height
                    Text { id: title; width: Math.min(implicitWidth, parent.width - number.width - 8); text: b.modelData.name; color: it.of.ink; font.pixelSize: 13; font.weight: Font.DemiBold; elide: Text.ElideRight; textFormat: Text.PlainText }
                    Text { visible: it.wide; anchors { left: title.right; leftMargin: 8; right: number.left; rightMargin: 8; baseline: title.baseline } text: b.modelData.note ?? ""; color: it.of.dim; font.pixelSize: 11; elide: Text.ElideRight; textFormat: Text.PlainText }
                    Bolt { id: bolt; visible: b.modelData.charging === true; anchors { right: parent.right; verticalCenter: title.verticalCenter } }
                    Text { id: number; anchors { right: bolt.visible ? bolt.left : parent.right; rightMargin: bolt.visible ? 2 : 0; baseline: title.baseline } text: b.modelData.text; color: b.modelData.hot ? Theme.alarm(of.back) : it.of.ink; font.pixelSize: 13; font.weight: Font.DemiBold; font.features: { "tnum": 1 } }
                    Rectangle {
                        id: track; anchors { bottom: parent.bottom; bottomMargin: 2 } width: parent.width; height: 7; radius: 3.5; color: Qt.alpha(it.of.ink, .13)
                        Rectangle { height: 7; radius: 3.5; width: Math.max(7, parent.width * Math.min(100, b.modelData.value) / 100); color: it.tone(b.modelData); Behavior on width { Glide { duration: Theme.slow } } }
                    }
                }
            }
        }
    }
}
