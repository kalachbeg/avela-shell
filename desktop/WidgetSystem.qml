import QtQuick
import "I18n.js" as T

// Processor, memory and disk. A click opens the panel with everything.
Widget {
    id: me
    words: numbers.values.map(v => v.name + " " + v.text).join(", ")
    // only what this design shows is asked for, and only while it can be seen
    property var asked: []
    readonly property var asks: !seen ? [] : ["eyes", ...({ line: ["wide", "curves"], panel: ["curves", "net", "cards"], list: ["wide", "curves", "net", "cards"], text: ["wide", "tops", "cards", "net"] }[look] ?? ["wide"])]
    function ask(now) { now.forEach(k => Usage[k]++); asked.forEach(k => Usage[k]--); asked = now }
    onAsksChanged: if (asks.join() !== asked.join()) ask(asks)
    Component.onDestruction: ask([])
    function hit() { if (!sample) Ui.toggle("system", screen) }
    WidgetNumbers {
        id: numbers; of: me; visible: ["rings", "bars"].includes(me.look) && !me.nested
        values: [[T.tr("Processor"), "cpu", Usage.cpu, ""], [T.tr("Memory"), "memory", Usage.ram, Usage.total ? Usage.size(Usage.taken) + " / " + Usage.size(Usage.total) : ""], [T.tr("Disk"), "drive-harddisk", Usage.disk, Usage.room ? T.tr("%1 free").replace("%1", Usage.size(Usage.room)) : ""]]
            .map(v => ({ name: v[0], icon: v[1], value: v[2], note: v[3], text: Math.round(v[2]) + "%", hot: v[2] > 90 }))
    }

    // small: one ring in the other, the names below
    readonly property bool nested: look === "rings" && size === "s"
    function tone(i) { const v = numbers.values[i]; return v.hot ? Theme.alarm(back) : Theme.material.mix(tint, ink, [0, .45, .8][i]) }
    Item {
        visible: me.nested; anchors { fill: parent; margins: 16 }
        Repeater {
            model: me.nested ? 3 : 0
            WidgetRing { required property int index; anchors.horizontalCenter: parent.horizontalCenter; y: index * 16; width: 140 - index * 32; thick: 11; value: numbers.values[index].value; ink: me.ink; tint: me.tone(index) }
        }
        Row {
            anchors.bottom: parent.bottom; width: parent.width
            Repeater {
                model: me.nested ? 3 : 0
                Column {
                    id: one
                    required property int index
                    width: parent.width / 3
                    Text { anchors.horizontalCenter: parent.horizontalCenter; text: numbers.values[one.index].text; color: me.ink; font { family: me.face(); variableAxes: me.axes(undefined, Font.DemiBold); pixelSize: 14; weight: Font.DemiBold; features: ({ "tnum": 1 }) } }
                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter; spacing: 4
                        Rectangle { width: 6; height: 6; radius: 3; color: me.tone(one.index); anchors.verticalCenter: parent.verticalCenter }
                        Text { text: ["CPU", "RAM", numbers.values[2].name][one.index]; color: me.dim; font.family: me.face(); font.variableAxes: me.axes(undefined, 500); font.pixelSize: 11 }
                    }
                }
            }
        }
    }

    // ---- the last minute and a half as a line, the numbers above it
    readonly property var shape: [22, 24, 21, 28, 35, 31, 44, 58, 49, 37, 33, 41, 52, 47, 36, 30, 27, 34, 38, 32, 26, 29, 33, 31]
    readonly property var quietly: shape.map(v => 44 + v / 9)
    function was(key) { return sample ? (key === "ram" ? quietly : key === "gpu" ? [...shape].reverse() : key === "up" ? shape.map((v, i) => shape[(i * 7) % 24] - 20) : shape) : Usage.past[key] }
    // the network has no end: its curve is measured by its own highest point
    component Trace: WidgetCurve {
        property string key
        readonly property var list: visible ? me.was(key) : []
        readonly property real peak: key === "down" || key === "up" ? Math.max(me.sample ? 60 : 65536, ...list) : 100
        readonly property int room: me.sample ? list.length : Math.max(12, Math.min(60, list.length))       // the first ones have the whole width
        thick: 2.4; ink: me.tint; points: list.map((v, i) => Qt.point(width - (list.length - 1 - i) * width / (room - 1), 2 + (1 - Math.min(1, v / peak)) * (height - 4)))
    }
    component Say: Text { color: me.ink; textFormat: Text.PlainText; elide: Text.ElideRight; font { family: me.face(); variableAxes: me.axes(undefined, Font.DemiBold); pixelSize: 13; weight: Font.DemiBold; features: ({ "tnum": 1 }) } }
    component Hush: Say { color: me.dim; font.weight: Font.Medium; font.variableAxes: me.axes(undefined, 500) }
    readonly property bool graphics: sample || Usage.gpu >= 0
    function mixed(n) { return Theme.material.mix(tint, ink, [0, .3, .55][n]) }
    readonly property var parts: [["cpu", T.tr("Processor"), sample ? 31 : Usage.cpu, "cpu-symbolic"], ...(graphics ? [["gpu", T.tr("Graphics"), sample ? 22 : Usage.gpu, "video-display-symbolic"]] : []), ["ram", T.tr("Memory"), sample ? 47 : Usage.ram, "memory-symbolic"]]
    readonly property var wires: [["down", "↓", sample ? "3,1 MB/s" : Usage.speed(Usage.down)], ["up", "↑", sample ? "0,8 MB/s" : Usage.speed(Usage.up)]]
    Item {
        id: graph
        visible: me.look === "line"; anchors.fill: parent
        Column {
            x: 20; y: 18; spacing: 9
            Text { text: T.tr("Processor"); color: me.dim; font { family: me.face(); variableAxes: me.axes(undefined, Font.DemiBold); pixelSize: 13; weight: Font.DemiBold } }
            Row {
                spacing: 4
                Figure { text: Math.round(me.sample ? 31 : Usage.cpu); size: me.size === "s" ? 38 : 44; spacing: -.02; family: me.face("grotesk"); weight: me.weight("grotesk"); color: me.ink }
                Text { text: "%"; color: me.dim; font { family: me.face("grotesk"); variableAxes: me.axes("grotesk", Font.DemiBold); pixelSize: 20; weight: Font.DemiBold } }
            }
        }
        Column {
            visible: me.size === "m"; anchors { right: parent.right; rightMargin: 20 } y: 17; spacing: 5
            Repeater {
                model: graph.visible ? numbers.values.slice(1) : []
                Row {
                    id: r
                    required property var modelData
                    anchors.right: parent.right; spacing: 8
                    Text { text: r.modelData.name; color: me.dim; font { family: me.face(); variableAxes: me.axes(undefined, Font.Medium); pixelSize: 13; weight: Font.Medium } }
                    Text { width: 38; horizontalAlignment: Text.AlignRight; text: r.modelData.text; color: r.modelData.hot ? Theme.alarm(me.back) : me.ink; font { family: me.face(); variableAxes: me.axes(undefined, Font.DemiBold); pixelSize: 13; weight: Font.DemiBold; features: ({ "tnum": 1 }) } }
                }
            }
        }
        Trace { x: 14; width: parent.width - 28; y: 104; height: parent.height - y - 14; key: "cpu"; thick: 2.8 }
    }

    // ---- a tall panel: a large number and its curve for each
    Loader { anchors { fill: parent; margins: 20; topMargin: 18; bottomMargin: 18 } active: me.look === "panel"; sourceComponent: Item {
        id: panel
        readonly property real one: (height - 92 - 14) / me.parts.length
        Repeater {
            model: me.parts.length
            Item {
                id: p
                required property int index
                readonly property var v: me.parts[index]
                y: index * panel.one; width: panel.width; height: panel.one - 14
                Hush { text: p.v[1] }
                Row { y: 24; spacing: 3
                    Figure { text: Math.round(p.v[2]); size: 31; spacing: -.02; family: me.face("grotesk"); weight: me.weight("grotesk"); color: p.v[2] > 90 ? Theme.alarm(me.back) : me.ink }
                    Text { text: "%"; color: me.dim; font { family: me.face("grotesk"); variableAxes: me.axes("grotesk", Font.DemiBold); pixelSize: 17; weight: Font.DemiBold } } }
                Trace { x: 88; y: 4; width: parent.width - x; height: parent.height - 4; key: p.v[0]; ink: me.mixed(p.index) }
            }
        }
        Rectangle { y: parent.height - 94; width: parent.width; height: 1; color: Qt.alpha(me.ink, .13) }
        Repeater {
            model: 2
            Item {
                id: w
                required property int index
                readonly property var v: me.wires[index]
                x: index * (panel.width + 18) / 2; y: panel.height - 80; width: (panel.width - 18) / 2; height: 80
                Row { spacing: 6; Say { text: w.v[1]; color: me.tint; font.pixelSize: 15 } Say { text: w.v[2]; font.pixelSize: 15 } }
                Trace { y: 28; width: parent.width; height: parent.height - y; key: w.v[0]; thick: 2; ink: me.mixed(w.index) }
            }
        }
    } }

    // ---- a short list: sign, number, thin curve
    Loader { anchors { fill: parent; margins: 18; topMargin: 15; bottomMargin: 15 } active: me.look === "list"; sourceComponent: Column {
        id: rows
        readonly property var all: [...me.parts.map(p => [p[0], p[3], Math.round(p[2]) + "%"]), ...(me.size === "l" ? me.wires.map(w => [w[0], w[1], w[2]]) : [["down", "↓", me.wires[0][2]]])]
        Repeater {
            model: rows.all.length
            Item {
                id: li
                required property int index
                readonly property var v: rows.all[index]
                width: rows.width; height: rows.height / rows.all.length
                WidgetSymbol { visible: li.v[1].length > 1 && li.v[0] !== "ram"; name: visible ? li.v[1] : ""; size: 18; color: me.dim; anchors.verticalCenter: parent.verticalCenter }
                // a stick of memory: the signs of the system have none in one colour
                Rectangle { visible: li.v[0] === "ram"; width: 18; height: 11; radius: 2; color: "transparent"; border { width: 1.6; color: me.dim } anchors.verticalCenter: parent.verticalCenter; Row { anchors.centerIn: parent; spacing: 2; Repeater { model: 3; Rectangle { width: 2; height: 4; color: me.dim } } } }
                Say { visible: li.v[1].length === 1; text: li.v[1]; width: 18; horizontalAlignment: Text.AlignHCenter; font.pixelSize: 17; color: me.dim; anchors.verticalCenter: parent.verticalCenter }
                Say { id: n; x: 30; text: li.v[2]; font.pixelSize: me.size === "l" ? 15 : 13; anchors.verticalCenter: parent.verticalCenter }
                Trace { x: me.size === "l" ? 118 : 104; width: parent.width - x; height: Math.min(30, parent.height - 10); anchors.verticalCenter: parent.verticalCenter; key: li.v[0]; thick: 1.8 }
            }
        }
    } }

    // ---- everything in text, as a terminal would say it
    Loader { anchors { fill: parent; margins: 20; topMargin: 18; bottomMargin: 16 } active: me.look === "text"; sourceComponent: Column {
        id: page
        spacing: 12
        component Mono: Text { color: me.ink; textFormat: Text.PlainText; elide: Text.ElideRight; font { family: me.face("mono"); variableAxes: me.axes("mono", Font.Medium); pixelSize: 12; weight: Font.Medium } }
        component Head: Item {
            id: h
            property string name; property real value
            width: page.width; height: 23
            Mono { text: h.name; font.weight: Font.Bold; anchors.verticalCenter: parent.verticalCenter }
            Row { x: 62; anchors.verticalCenter: parent.verticalCenter; spacing: 4; Repeater { model: 24; Rectangle { required property int index; width: 4; height: 4; radius: 2; color: index < Math.round(h.value * .24) ? me.tint : Qt.alpha(me.ink, .2) } } }
            Mono { anchors { right: parent.right; verticalCenter: parent.verticalCenter } text: Math.round(h.value) + "%"; color: h.value > 90 ? Theme.alarm(me.back) : me.ink; font.weight: Font.Bold }
        }
        component Pair: Item { id: q; property string name; property string value; width: page.width; height: 17; Mono { x: 12; width: parent.width - 100; text: q.name; color: me.dim } Mono { anchors.right: parent.right; text: q.value; color: me.dim } }
        function span(s) { const d = Math.floor(s / 86400), h = Math.floor(s / 3600) % 24, m = Math.floor(s / 60) % 60; return (d ? d + T.tr("d") + " " : "") + (d || h ? h + T.tr("h") + " " : "") + m + T.tr("m") }
        Item { width: page.width; height: 22; Mono { text: T.tr("Running for"); color: me.tint; font.weight: Font.Bold } Mono { anchors.right: parent.right; text: page.span(me.sample ? 47340 : Usage.uptime) } }
        Head { name: "CPU"; value: me.sample ? 31 : Usage.cpu }
        Repeater { model: 3; Pair { required property int index; readonly property var e: me.sample ? [["firefox", 1.9], ["kwin_wayland", 1.5], ["elisa", .9]][index] : Usage.busiest[index]; name: e?.[0] ?? "·"; value: e ? Qt.locale().toString(e[1], "f", 1) + "%" : "" } }
        Head { name: "RAM"; value: me.sample ? 47 : Usage.ram }
        Repeater { model: 3; Pair { required property int index; readonly property var e: me.sample ? [["firefox", 1.6e9], ["plasmashell", 6.4e8], ["elisa", 3.1e8]][index] : Usage.largest[index]; name: e?.[0] ?? "·"; value: e ? e[1] > 1e9 ? Usage.size(e[1]) : Math.round(e[1] / 1048576) + " MB" : "" } }
        Head { visible: me.graphics; name: "GPU"; value: me.sample ? 22 : Usage.gpu }
        Head { name: "DISK"; value: me.sample ? 52 : Usage.disk }
        Item { width: page.width; height: 23; Mono { text: "NET"; font.weight: Font.Bold; anchors.verticalCenter: parent.verticalCenter } Mono { anchors { right: parent.right; verticalCenter: parent.verticalCenter } text: "↓ " + me.wires[0][2] + "   ↑ " + me.wires[1][2] } }
    } }
}
