import QtQuick
import "I18n.js" as T

// What time it is elsewhere: up to four towns in a list, as small clocks, or one of them large.
Widget {
    id: me
    readonly property var here: Qt.locale()
    readonly property date now: Widgets.now
    readonly property var zones: (it.zones ?? ["America/New_York", "Europe/London", "Asia/Tokyo", "Australia/Sydney"]).slice(0, most)
    readonly property int most: look === "open" ? 1 : look === "dials" ? ({ s: 1, m: 3, l: 4 })[size] : ({ s: 2, m: 3, l: 4 })[size]
    onZonesChanged: Zones.want(zones)
    Component.onCompleted: Zones.want(zones)
    readonly property string form: here.timeFormat(Locale.ShortFormat)
    function clock(d) { return d ? here.toString(d, form) : "–" }
    function apart(z) { if (!Zones.known[z]) return ""; const m = Zones.apart(z, now), a = Math.abs(m), h = Math.floor(a / 60), r = a % 60; return m === 0 ? T.tr("Same time") : (m > 0 ? "+" : "−") + h + (r ? ":" + String(r).padStart(2, "0") : "") + " " + T.tr("h") }
    function day(z) { const d = Zones.at(z, now); return !d || d.getDate() === now.getDate() ? "" : d > now ? T.tr("Tomorrow") : T.tr("Yesterday") }
    uses: true
    words: zones.map(z => Zones.town(z) + " " + clock(Zones.at(z, now))).join(", ")
    more: [{ text: T.tr("Choose towns") + " …", icon: "find-location-symbolic", run: () => choose() }, ...parts.entries]
    WidgetParts { id: parts; of: me; all: [["apart", T.tr("How far apart")]] }
    function choose() { if (sample) return; Zones.list(); Desk.show("pick", { title: T.tr("Choose towns"), icon: "", most: 4, chosen: it.zones ?? [], point: mapToItem(null, width / 2, height / 2), all: () => Zones.towns, name: Zones.town, done: l => change({ zones: l }) }, screen) }
    function hit() { choose() }
    Loader { anchors.fill: parent; sourceComponent: ({ rows: rows, dials: dials, open: open })[me.look] ?? rows }

    Component { id: rows; Column {
        id: col
        readonly property int n: me.zones.length
        anchors { fill: parent; leftMargin: 20; rightMargin: 20; topMargin: 8; bottomMargin: 8 }
        Repeater {
            model: me.zones
            Item {
                id: one
                required property string modelData
                required property int index
                readonly property var time: Zones.at(modelData, me.now)
                width: col.width; height: col.height / Math.max(2, col.n)
                Rectangle { visible: one.index > 0; width: parent.width; height: 1; color: Qt.alpha(me.ink, .1) }
                Column {
                    anchors.verticalCenter: parent.verticalCenter; width: number.visible && me.size !== "s" ? number.x - 10 : parent.width; spacing: me.size === "s" ? 5 : 1
                    Text { width: parent.width; text: Zones.town(one.modelData); color: me.size === "s" ? me.dim : me.ink; font.family: me.face("grotesk"); font.variableAxes: me.axes("grotesk", Font.DemiBold); font.pixelSize: me.size === "s" ? 14 : 17; font.weight: Font.DemiBold; elide: Text.ElideRight }
                    Text { visible: me.size !== "s"; width: parent.width; text: [parts.has("apart") ? me.apart(one.modelData) : "", me.day(one.modelData)].filter(t => t).join("  ·  "); color: me.dim; font.pixelSize: 12; elide: Text.ElideRight }
                    WidgetWord { visible: me.size === "s"; text: me.clock(one.time); like: "0"; tall: 31; most: parent.width; family: me.face("grotesk"); weight: Math.max(600, me.weight("grotesk") - 100); color: me.ink }
                }
                WidgetWord { id: number; visible: me.size !== "s"; anchors.right: parent.right; y: (parent.height - base) / 2; text: me.clock(one.time); like: "0"; tall: 27; most: col.width * .5; family: me.face("grotesk"); weight: Math.max(600, me.weight("grotesk") - 100); color: one.time && one.time.getHours() >= 6 && one.time.getHours() < 18 ? me.ink : me.tint }
            }
        }
    } }
    Component { id: dials; Row {
        id: row
        readonly property bool side: me.size === "m"
        anchors { fill: parent; margins: side ? 10 : 14 }
        Repeater {
            model: me.zones
            Item {
                id: one
                required property string modelData
                readonly property var time: Zones.at(modelData, me.now)
                width: row.width / me.zones.length; height: row.height
                WidgetDial { id: dial; anchors.horizontalCenter: parent.horizontalCenter; width: Math.min(parent.width - 14, row.height - (row.side ? 24 : 52)); y: row.side ? 0 : (row.height - width - 50) / 2; time: one.time; ink: me.ink; tint: me.tint; paper: me.back }
                Text { id: name; anchors.horizontalCenter: parent.horizontalCenter; y: dial.y + dial.height + (row.side ? 5 : 9); width: Math.min(implicitWidth, parent.width - 4); text: Zones.town(one.modelData); color: me.ink; font.family: me.face("grotesk"); font.variableAxes: me.axes("grotesk", Font.DemiBold); font.pixelSize: row.side ? 13 : 15; font.weight: Font.DemiBold; elide: Text.ElideRight }
                Text { visible: !row.side; anchors { horizontalCenter: parent.horizontalCenter; top: name.bottom } text: me.clock(one.time); color: me.dim; font.pixelSize: 14; font.features: ({ "tnum": 1 }) }
            }
        }
    } }
    Component { id: open; Item {
        readonly property string zone: me.zones[0]
        readonly property bool small: me.size === "s"
        readonly property string note: [parts.has("apart") ? me.apart(zone) : "", me.day(zone)].filter(t => t).join(", ")
        WidgetWord { id: big; anchors.horizontalCenter: parent.horizontalCenter; y: parent.small ? 14 : 34; text: me.clock(Zones.at(parent.zone, me.now)); like: "0"; tall: parent.small ? 46 : 96; most: parent.width - 16; family: me.face("grotesk"); weight: me.weight("grotesk"); color: me.ink; tight: -.045 }
        Text { anchors.horizontalCenter: parent.horizontalCenter; y: big.y + big.base + (parent.small ? 9 : 16); width: Math.min(implicitWidth, parent.width - 8); text: Zones.town(parent.zone) + (parent.small || !parent.note ? "" : "  ·  " + parent.note); color: me.tint; font.family: me.face("grotesk"); font.variableAxes: me.axes("grotesk", Font.DemiBold); font.pixelSize: parent.small ? 16 : 22; font.weight: Font.DemiBold; elide: Text.ElideRight }
    } }
}
