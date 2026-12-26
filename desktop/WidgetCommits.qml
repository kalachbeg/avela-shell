import QtQuick
import "I18n.js" as T

// A year of commits, a field for each day: of a name on GitHub (what anyone can see there, asked every few hours) or of the folders on this computer, without the net.
// Nothing is asked before a name or a folder was chosen.
Widget {
    id: me
    readonly property var here: Qt.locale()
    readonly property date now: Widgets.now
    readonly property string user: it.user ?? ""
    readonly property var folders: it.folders ?? []
    readonly property bool chosen: user !== "" || folders.length > 0 || sample
    readonly property string trouble: read.got?.error ?? ""
    readonly property var days: sample ? example : read.got?.days ?? ({})
    readonly property var example: { const r = {}; let x = 7; for (let i = 0; i < 370; i++) { x = (x * 1103 + 12345) % 65536; const d = Cal.shift(now, -i), w = d.getDay() % 6 === 0 ? .3 : 1; if (x / 65536 < .72 * w + .1) r[Cal.iso(d)] = 1 + Math.floor(Math.pow((x >> 3) % 97 / 97, 3) * 14) } return r }
    readonly property int rowOf: here.firstDayOfWeek % 7
    readonly property int total: Object.keys(days).reduce((a, d) => a + days[d], 0)
    // how strong a day is: in four steps, from the busiest of the usual days
    readonly property int busiest: { const l = Object.values(days).sort((a, b) => a - b); return Math.max(4, l[Math.floor(l.length * .92)] ?? 4) }
    readonly property int row: { let n = 0, d = days[Cal.iso(now)] ? 0 : 1; while (days[Cal.iso(Cal.shift(now, -d))]) { n++; d++ } return n }
    readonly property string title: sample ? "GitHub" : user || (folders.length === 1 ? folders[0].split("/").pop() : T.tr("My projects"))
    readonly property string note: trouble === "nobody" ? T.tr("Nobody on GitHub has this name") : trouble && !read.got.days ? T.tr("GitHub cannot be reached") : !read.got && !sample ? T.tr("One moment") + " …" : T.tr(total === 1 ? "%1 commit in a year" : "%1 commits in a year").replace("%1", total)
    uses: true
    words: chosen ? title + ", " + note : T.tr("Choose what to count")
    more: [{ text: T.tr("Name on GitHub") + " …", icon: "globe-symbolic", run: () => name() }, { text: T.tr("Folders on this computer") + " …", icon: "folder-symbolic", run: () => pick() }, ...parts.entries]
    WidgetParts { id: parts; of: me; all: [["count", T.tr("How many")], ["row", T.tr("Days in a row")]] }
    Reads { id: read; seen: me.seen && !me.sample; every: 240; watch: me.folders.map(p => p + "/.git/logs/HEAD"); command: me.user ? ["projects.py", "github", me.user] : me.folders.length ? ["projects.py", "days", ...me.folders] : [] }
    function name() { if (!sample) Desk.show("line", { title: T.tr("Name on GitHub"), text: user, note: T.tr("Avela then asks github.com for the public grid of this name every few hours."), fit: /^[A-Za-z0-9](?:[A-Za-z0-9-]{0,38})$/, point: mapToItem(null, width / 2, height / 2), done: t => change({ user: t, folders: undefined }) }, screen) }
    function pick() { if (!sample) Projects.pick(me, 20, l => change({ folders: l, user: undefined })) }
    function hit() { if (sample) return; if (!chosen) name(); else if (user) Start.go(["xdg-open", "https://github.com/" + user]); else pick() }
    Loader { anchors.fill: parent; sourceComponent: !me.chosen ? ask : me.look === "number" ? number : grid }
    Component { id: ask; Item { WidgetAsk { of: me; icon: "kdevelop"; text: T.tr("Choose what to count") } } }

    // drawn once a day and when something new came in
    component Field: Canvas {
        id: sheet
        property int weeks: 53
        readonly property real step: width / weeks
        readonly property real side: step - Math.max(1.5, step * .2)
        readonly property string key: [Cal.iso(me.now), me.ink, me.tint, width, height, weeks].join(" ")
        readonly property var days: me.days
        onDaysChanged: requestPaint()
        height: step * 7
        onKeyChanged: requestPaint()
        onPaint: {
            const c = getContext("2d"); c.reset(); if (width < 20) return
            const back = (me.now.getDay() - me.rowOf + 7) % 7, first = Cal.shift(me.now, -(weeks - 1) * 7 - back), r = side * .26
            for (let i = 0; i <= (weeks - 1) * 7 + back; i++) {
                const n = me.days[Cal.iso(Cal.shift(first, i))] ?? 0, x = Math.floor(i / 7) * step, y = i % 7 * step
                c.fillStyle = n ? Qt.alpha(me.tint, [.32, .54, .77, 1][Math.min(3, Math.floor(n / me.busiest * 3.99))]) : Qt.alpha(me.ink, .1)
                c.beginPath(); c.roundedRect(x, y, side, side, r, r); c.fill()
            }
        }
    }
    Component { id: grid; Item {
        id: all
        readonly property int weeks: ({ s: 11, m: 26, l: 53 })[me.size]
        readonly property bool small: me.size === "s"
        readonly property real room: width - 40
        Text { id: head; x: 20; y: 15; width: Math.min(implicitWidth, all.small ? parent.width - 40 : (parent.width - 40) * .55); text: me.title; color: me.ink; font.family: me.face("grotesk"); font.variableAxes: me.axes("grotesk", Font.Bold); font.pixelSize: 17; font.weight: Font.Bold; elide: Text.ElideRight; textFormat: Text.PlainText }
        Text { visible: !all.small && (parts.has("count") || me.trouble !== ""); anchors { right: parent.right; rightMargin: 20; baseline: head.baseline } width: Math.min(implicitWidth, parent.width - 52 - head.width); text: me.note; color: me.dim; font.pixelSize: 13; elide: Text.ElideRight }
        Row {      // the months above their first week
            id: names; visible: !all.small; x: 20; y: field.y - 19
            Repeater {
                model: all.weeks
                Item { required property int index; readonly property date day: Cal.shift(me.now, -((me.now.getDay() - me.rowOf + 7) % 7) - (all.weeks - 1 - index) * 7); width: field.step; height: 14
                    Text { visible: parent.day.getDate() <= 7 && parent.index < all.weeks - 2; text: me.here.standaloneMonthName(parent.day.getMonth(), Locale.ShortFormat).replace(".", ""); color: me.dim; font.pixelSize: 11; font.weight: Font.Medium } }
            }
        }
        Field { id: field; x: 20; width: all.room; weeks: all.weeks; y: all.small ? 49 : Math.max(62, (parent.height - height + 40) / 2) }
        Text { visible: all.small && (parts.has("count") || me.trouble !== ""); x: 20; anchors { bottom: parent.bottom; bottomMargin: 16 } width: parent.width - 40; text: me.trouble && !me.total ? me.note : T.tr(me.total === 1 ? "%1 commit" : "%1 commits").replace("%1", me.total); color: me.dim; font.pixelSize: 14; font.weight: Font.Medium; elide: Text.ElideRight }
        Row { visible: me.size === "l"; spacing: 5; anchors { right: parent.right; rightMargin: 20; bottom: parent.bottom; bottomMargin: 14 }
            Text { text: T.tr("Less"); color: me.dim; font.pixelSize: 11; anchors.verticalCenter: parent.verticalCenter }
            Repeater { model: [0, .32, .54, .77, 1]; Rectangle { required property real modelData; width: 10; height: 10; radius: 3; anchors.verticalCenter: parent.verticalCenter; color: modelData ? Qt.alpha(me.tint, modelData) : Qt.alpha(me.ink, .1) } }
            Text { text: T.tr("More"); color: me.dim; font.pixelSize: 11; anchors.verticalCenter: parent.verticalCenter } }
        Text { visible: me.size === "l" && me.row > 1 && parts.has("row"); x: 20; anchors { bottom: parent.bottom; bottomMargin: 13 } text: T.tr("%1 days in a row").replace("%1", me.row); color: me.ink; font.pixelSize: 13; font.weight: Font.DemiBold }
    } }
    // today and the last weeks
    Component { id: number; Item {
        readonly property int today: me.days[Cal.iso(me.now)] ?? 0
        WidgetWord { id: big; x: 22; y: 24; text: parent.today; like: "0"; family: me.face("tall"); weight: me.weight("tall"); color: me.ink; tall: 88; most: parent.width * .5 }
        Text { x: big.x + big.implicitWidth + 14; width: parent.width - x - 12; y: big.y + big.base - height + 4; text: T.tr(parent.today === 1 ? "commit today" : "commits today"); wrapMode: Text.Wrap; maximumLineCount: 2; color: me.tint; font.family: me.face("grotesk"); font.variableAxes: me.axes("grotesk", Font.Bold); font.pixelSize: 16; font.weight: Font.Bold; lineHeight: .95 }
        Field { x: 22; width: parent.width - 42; weeks: me.size === "s" ? 18 : 30; anchors { bottom: parent.bottom; bottomMargin: 18 } }
    } }
}
