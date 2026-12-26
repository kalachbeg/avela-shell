import QtQuick

// What the widgets for the system and for batteries share: one to four values as rings, as bars, or as tiles that are filled.
Item {
    id: it
    required property var of            // the widget
    property var values: []             // { name, icon, value, note, text, hot, charging }; three in the square: { short } too
    readonly property bool rings: of.look === "rings"
    readonly property bool wide: of.size !== "s"
    readonly property int count: values.length
    anchors.fill: parent
    function tone(v) { return v.hot ? Theme.alarm(of.back) : of.tint }

    component Bolt: WidgetSymbol { size: 14; name: "battery-full-charging-symbolic"; color: it.of.ink }
    component Say: Text { color: it.of.ink; textFormat: Text.PlainText; elide: Text.ElideRight; font { family: it.of.face(); variableAxes: it.of.axes(undefined, Font.DemiBold); pixelSize: 13; weight: Font.DemiBold; features: ({ "tnum": 1 }) } }
    readonly property bool cells: of.look === "cells"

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
                Text { id: value; anchors { horizontalCenter: parent.horizontalCenter; top: ring.bottom; topMargin: it.count === 1 && !it.wide ? 8 : 4 } text: r.modelData.text; color: it.of.ink; font { family: it.of.face(); variableAxes: it.of.axes(undefined, Font.DemiBold); pixelSize: it.count === 1 && !it.wide ? 19 : 13; weight: Font.DemiBold; features: ({ "tnum": 1 }) } }
                Bolt { visible: r.modelData.charging === true; anchors { left: value.right; leftMargin: 2; verticalCenter: value.verticalCenter } }
                Accessible.role: Accessible.StaticText; Accessible.name: r.modelData.name + " " + r.modelData.text
            }
        }
    }

    // ---- bars
    Column {
        visible: !it.rings && !it.cells; anchors { left: parent.left; right: parent.right; leftMargin: 18; rightMargin: 18; verticalCenter: parent.verticalCenter }
        spacing: it.count > 3 ? 11 : it.wide ? 20 : 18
        Repeater {
            model: it.rings || it.cells ? [] : it.values
            Item {
                id: b
                required property var modelData
                width: parent.width; height: it.count > 3 ? 36 : it.wide ? 40 : 38
                Accessible.role: Accessible.StaticText; Accessible.name: b.modelData.name + " " + b.modelData.text
                Icon { id: sign; visible: it.wide; implicitSize: 28; name: b.modelData.icon; anchors.verticalCenter: parent.verticalCenter }
                Item {
                    x: it.wide ? 42 : 0; width: parent.width - x; height: parent.height
                    Text { id: title; width: Math.min(implicitWidth, parent.width - number.width - 8); text: b.modelData.name; color: it.of.ink; font { family: it.of.face(); variableAxes: it.of.axes(undefined, Font.DemiBold); pixelSize: 13; weight: Font.DemiBold } elide: Text.ElideRight; textFormat: Text.PlainText }
                    Text { visible: it.wide; anchors { left: title.right; leftMargin: 8; right: number.left; rightMargin: 8; baseline: title.baseline } text: b.modelData.note ?? ""; color: it.of.dim; font.family: it.of.face(); font.variableAxes: it.of.axes(undefined, 500); font.pixelSize: 11; elide: Text.ElideRight; textFormat: Text.PlainText }
                    Bolt { id: bolt; visible: b.modelData.charging === true; anchors { right: parent.right; verticalCenter: title.verticalCenter } }
                    Text { id: number; anchors { right: bolt.visible ? bolt.left : parent.right; rightMargin: bolt.visible ? 2 : 0; baseline: title.baseline } text: b.modelData.text; color: b.modelData.hot ? Theme.alarm(of.back) : it.of.ink; font { family: it.of.face(); variableAxes: it.of.axes(undefined, Font.DemiBold); pixelSize: 13; weight: Font.DemiBold; features: ({ "tnum": 1 }) } }
                    Rectangle {
                        id: track; anchors { bottom: parent.bottom; bottomMargin: 2 } width: parent.width; height: 7; radius: 3.5; color: Qt.alpha(it.of.ink, .13)
                        Rectangle { height: 7; radius: 3.5; width: Math.max(7, parent.width * Math.min(100, b.modelData.value) / 100); color: it.tone(b.modelData); Behavior on width { Glide { duration: Theme.slow } } }
                    }
                }
            }
        }
    }

    // ---- tiles, each filled as far as its value goes
    Grid {
        id: tiles
        visible: it.cells; anchors { fill: parent; margins: 12 } spacing: 8; columns: it.wide ? Math.min(it.count, 2) : it.count > 2 ? 2 : 1
        readonly property int rows_: Math.ceil(it.count / Math.max(1, columns))
        Repeater {
            model: it.cells ? it.values : []
            Rectangle {
                id: t
                required property var modelData
                required property int index
                // an odd last one takes the whole row
                readonly property bool alone: it.count % tiles.columns === 1 && index === it.count - 1 && tiles.columns > 1
                width: alone ? tiles.width : (tiles.width - (tiles.columns - 1) * 8) / tiles.columns; height: (tiles.height - (tiles.rows_ - 1) * 8) / tiles.rows_; radius: 13; color: Qt.alpha(it.of.ink, .08); clip: true
                Accessible.role: Accessible.StaticText; Accessible.name: t.modelData.name + " " + t.modelData.text
                Rectangle { width: Math.max(parent.radius * 2, parent.width * Math.min(100, t.modelData.value) / 100); height: parent.height; radius: parent.radius; color: Qt.alpha(it.tone(t.modelData), it.of.ground === "tint" ? .18 : .27); Behavior on width { Glide { duration: Theme.slow } } }
                Column {
                    x: 12; anchors.verticalCenter: parent.verticalCenter; width: parent.width - 24; spacing: 0
                    Row { spacing: 3; Say { text: t.modelData.text; font.pixelSize: tiles.rows_ > 2 || t.width < 100 ? 18 : 24 } Bolt { visible: t.modelData.charging === true; anchors.verticalCenter: parent.verticalCenter } }
                    Say { width: parent.width; text: t.modelData.name; color: it.of.dim; font.pixelSize: 12; font.weight: Font.Medium }
                }
            }
        }
    }
}
