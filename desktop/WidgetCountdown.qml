import QtQuick
import "I18n.js" as T

// The days until something. As long as nothing was chosen it counts to New Year; a click opens the field for a name and a day.
Widget {
    id: me
    readonly property var here: Qt.locale()
    readonly property date now: Widgets.now
    readonly property bool own: !!it.day
    readonly property date goal: own ? Cal.day(it.day) : new Date(now.getFullYear() + 1, 0, 1)
    readonly property string title: own ? it.title || Cal.big(here.toString(goal, "d MMMM")) : T.tr("New Year")
    readonly property int days: Math.round((Date.UTC(goal.getFullYear(), goal.getMonth(), goal.getDate()) - Date.UTC(now.getFullYear(), now.getMonth(), now.getDate())) / 864e5)
    readonly property int count: Math.abs(days)
    readonly property string unit: days === 0 ? T.tr("Today") : days < 0 ? T.tr(count === 1 ? "day ago" : "days ago") : T.tr(count === 1 ? "day left" : "days left")
    readonly property string when: Cal.near(Cal.iso(goal)) + " " + goal.getFullYear()
    // how much of the way is behind; from the day it was made
    readonly property real gone: { const a = own ? Cal.day(it.from ?? Cal.iso(now)) : new Date(now.getFullYear(), 0, 1), all = goal - a; return all > 0 ? Math.max(0, Math.min(1, (now - a) / all)) : 1 }
    uses: true
    words: title + ": " + (days ? count + " " : "") + unit
    more: [{ text: T.tr("Name and day") + " …", icon: "document-edit-symbolic", run: () => edit() }, ...parts.entries]
    WidgetParts { id: parts; of: me; all: [["day", T.tr("Date")], ["line", T.tr("Line")]] }
    function edit() { if (!sample) Desk.show("day", { title: own ? it.title ?? "" : "", day: Cal.iso(goal), point: mapToItem(null, width / 2, height / 2), done: (t, d) => change({ title: t, day: d, from: own && it.day === d ? it.from : Cal.iso(now) }) }, screen) }
    function hit() { edit() }
    Loader { anchors.fill: parent; sourceComponent: ({ number: number, line: line, open: open })[me.look] ?? number }

    component Title: Text { text: me.title; color: me.tint; font.family: me.face("grotesk"); font.variableAxes: me.axes("grotesk", Font.Bold); font.pixelSize: 18; font.weight: Font.Bold; elide: Text.ElideRight; textFormat: Text.PlainText }
    component Track: Rectangle { visible: parts.has("line"); height: 6; radius: 3; color: Qt.alpha(me.ink, .13); Rectangle { height: 6; radius: 3; width: Math.max(6, parent.width * me.gone); color: me.tint } }

    Component { id: number; Item {
        readonly property bool wide: me.size === "m"
        Title { x: 20; y: 16; width: parent.width - 40; wrapMode: Text.Wrap; maximumLineCount: 1 }
        WidgetWord { id: big; x: 21; y: 57; text: me.count; like: "0"; family: me.face("tall"); weight: me.weight("tall"); color: me.ink; tall: parent.height - 125; most: parent.width - (parent.wide ? 150 : 44) }
        Text { visible: !parent.wide; x: 20; y: 57 + parent.height - 125 + 9; text: me.unit; color: me.dim; font.family: me.face("grotesk"); font.variableAxes: me.axes("grotesk", Font.Medium); font.pixelSize: 15; font.weight: Font.Medium; width: parent.width - 40; elide: Text.ElideRight }
        Column { visible: parent.wide; x: big.x + big.implicitWidth + 14; width: parent.width - x - 16; y: big.y + big.base - height + 5
            Text { width: parent.width; text: me.unit; color: me.ink; font.family: me.face("grotesk"); font.variableAxes: me.axes("grotesk", Font.DemiBold); font.pixelSize: 20; font.weight: Font.DemiBold; elide: Text.ElideRight }
            Text { width: parent.width; visible: parts.has("day"); text: me.when; color: me.dim; font.pixelSize: 13; elide: Text.ElideRight } }
        Track { x: 20; width: parent.width - 40; anchors { bottom: parent.bottom; bottomMargin: 20 } }
    } }
    Component { id: line; Item {
        WidgetWord { id: big; anchors.right: parent.right; anchors.rightMargin: 22; y: 22; text: me.count; like: "0"; family: me.face("tall"); weight: me.weight("tall"); color: me.ink; tall: 44; most: parent.width * .4 }
        Title { x: 20; y: 17; width: big.x - 34; }
        Text { x: 20; y: 43; width: big.x - 34; text: me.days && parts.has("day") ? me.unit + "  ·  " + me.when : me.unit; color: me.dim; font.pixelSize: 13; elide: Text.ElideRight }
        Track { x: 20; width: parent.width - 42; anchors { bottom: parent.bottom; bottomMargin: 19 } }
    } }
    Component { id: open; Item {
        readonly property real k: height / 228
        WidgetWord { id: big; anchors.horizontalCenter: parent.horizontalCenter; y: 14 * parent.k; text: me.days ? me.count : me.unit; like: me.days ? "0" : "H"; family: me.face("grotesk"); weight: Math.max(700, me.weight("grotesk")); color: me.ink; tall: 112 * parent.k; most: parent.width - 20; tight: -.05 }
        Text { anchors.horizontalCenter: parent.horizontalCenter; y: 140 * parent.k; width: Math.min(implicitWidth, parent.width - 16); text: me.days ? me.unit : me.when; color: me.dim; font.family: me.face("grotesk"); font.variableAxes: me.axes("grotesk", Font.Medium); font.pixelSize: 20 * parent.k; font.weight: Font.Medium }
        Title { anchors.horizontalCenter: parent.horizontalCenter; y: 168 * parent.k; width: Math.min(implicitWidth, parent.width - 16); font.pixelSize: 32 * parent.k }
    } }
}
