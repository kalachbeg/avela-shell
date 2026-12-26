import QtQuick
import "I18n.js" as T

// The date: as a large number, as a leaf of a tear-off calendar, in its week, or in letters. A click opens the calendar.
Widget {
    id: me
    readonly property var here: Qt.locale()
    readonly property date now: Widgets.now
    readonly property string weekday: Cal.big(here.dayName(now.getDay()))
    readonly property string month: Cal.big(here.standaloneMonthName(now.getMonth()))
    readonly property string date: String(now.getDate())
    // the week that the year counts, as the calendars of Europe do
    readonly property int week: { const d = new Date(Date.UTC(now.getFullYear(), now.getMonth(), now.getDate())); d.setUTCDate(d.getUTCDate() + 4 - (d.getUTCDay() || 7)); return Math.ceil(((d - Date.UTC(d.getUTCFullYear(), 0, 1)) / 864e5 + 1) / 7) }
    // "26 December" in the order of the language, without weekday and year
    readonly property string both: here.toString(now, here.dateFormat(Locale.LongFormat).replace(/'(den|de|den )' ?/g, "").replace(/d{3,4}[^dMy']*|[,\s]*('de' )?y+('[^']*')?\.?/g, "").trim() || "d MMMM")
    uses: true
    more: look === "number" && size === "m" ? parts.entries : []
    WidgetParts { id: parts; of: me; all: [["week", T.tr("Week")]] }
    words: weekday + " " + both
    function hit() { if (!sample) Ui.toggle("history", screen) }
    Loader { anchors.fill: parent; sourceComponent: ({ number: number, leaf: leaf, week: strip, open: letters })[me.look] ?? number }

    Component { id: number; Item {
        readonly property bool wide: me.size === "m"
        Text { id: top; visible: !parent.wide; x: 20; y: 16; width: parent.width - 40; text: me.weekday; color: me.tint; font.family: me.face("grotesk"); font.variableAxes: me.axes("grotesk", Font.Bold); font.pixelSize: 19; font.weight: Font.Bold; elide: Text.ElideRight }
        WidgetWord {
            id: big; text: me.date; family: me.face("tall"); weight: me.weight("tall"); color: me.ink; like: "0"; most: parent.wide ? 176 : parent.width - 44; tall: parent.wide ? parent.height - 48 : parent.height - 104
            x: 22; y: parent.wide ? (parent.height - base) / 2 : 56
        }
        Text { visible: !parent.wide; x: 20; anchors { bottom: parent.bottom; bottomMargin: 14 } width: parent.width - 40; text: me.month; color: me.dim; font.family: me.face("grotesk"); font.variableAxes: me.axes("grotesk", Font.Medium); font.pixelSize: 15; font.weight: Font.Medium; elide: Text.ElideRight }
        Column {
            visible: parent.wide; x: big.x + big.implicitWidth + 20; width: parent.width - x - 14; y: big.y - 4; spacing: 0
            Text { width: parent.width; text: me.weekday; color: me.tint; font.family: me.face("grotesk"); font.variableAxes: me.axes("grotesk", Font.Bold); font.pixelSize: 24; font.weight: Font.Bold; fontSizeMode: Text.HorizontalFit; minimumPixelSize: 13; elide: Text.ElideRight }
            Text { width: parent.width; text: me.month; color: me.ink; font.family: me.face("grotesk"); font.variableAxes: me.axes("grotesk", Font.Medium); font.pixelSize: 19; font.weight: Font.Medium; fontSizeMode: Text.HorizontalFit; minimumPixelSize: 12; elide: Text.ElideRight }
        }
        Text { visible: parent.wide && parts.has("week"); x: big.x + big.implicitWidth + 20; y: big.y + big.base - baselineOffset; width: parent.width - x - 14; text: T.tr("Week") + " " + me.week; color: me.dim; font.family: me.face("grotesk"); font.variableAxes: me.axes("grotesk", Font.Normal); font.pixelSize: 14; elide: Text.ElideRight }
    } }

    Component { id: leaf; Item {
        id: sheet
        readonly property real k: height / 228
        readonly property color on: Theme.textOn(me.tint)
        Rectangle { width: parent.width; height: Math.round(54 * sheet.k); color: me.tint; topLeftRadius: Theme.radius + 6; topRightRadius: topLeftRadius
            Text { anchors.centerIn: parent; width: parent.width - 28; horizontalAlignment: Text.AlignHCenter; text: me.month; color: sheet.on; font.family: me.face("grotesk"); font.variableAxes: me.axes("grotesk", Font.Bold); font.pixelSize: 21 * sheet.k; font.weight: Font.Bold; fontSizeMode: Text.HorizontalFit; minimumPixelSize: 11 }
        }
        WidgetWord { id: big; anchors.horizontalCenter: parent.horizontalCenter; y: 78 * sheet.k; text: me.date; family: me.face("grotesk"); weight: Math.max(600, me.weight("grotesk")); color: me.ink; like: "0"; tall: 88 * sheet.k; most: parent.width - 40; tight: -.05 }
        Text { anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 15 * sheet.k } width: parent.width - 28; horizontalAlignment: Text.AlignHCenter; text: me.weekday; color: me.dim; font.family: me.face("grotesk"); font.variableAxes: me.axes("grotesk", Font.Medium); font.pixelSize: 17 * sheet.k; font.weight: Font.Medium; fontSizeMode: Text.HorizontalFit; minimumPixelSize: 11 }
    } }

    Component { id: strip; Row {
        id: row
        readonly property int first: me.here.firstDayOfWeek % 7
        readonly property real one: width / 7
        anchors { fill: parent; margins: 10 }
        Repeater {
            model: 7
            Item {
                id: cell
                required property int index
                readonly property date day: Cal.shift(me.now, index - (me.now.getDay() - row.first + 7) % 7)
                readonly property bool today: Cal.iso(day) === Cal.iso(me.now)
                readonly property bool over: day < me.now && !today
                width: row.one; height: row.height
                Rectangle { visible: cell.today; anchors { fill: parent; leftMargin: Math.max(1, (row.one - 62) / 2); rightMargin: anchors.leftMargin } radius: Theme.radius; color: me.tint }
                Text { anchors.horizontalCenter: parent.horizontalCenter; y: 13; text: me.here.dayName(cell.day.getDay(), Locale.ShortFormat).replace(".", ""); color: cell.today ? Theme.textOn(me.tint) : me.dim; opacity: cell.today ? .85 : 1; font.family: me.face("grotesk"); font.variableAxes: me.axes("grotesk", Font.DemiBold); font.pixelSize: 13; font.weight: Font.DemiBold }
                WidgetWord { anchors.horizontalCenter: parent.horizontalCenter; y: 47; text: String(cell.day.getDate()); like: "0"; tall: 24; most: row.one - 10; family: me.face("grotesk"); weight: cell.today ? 800 : 600; color: cell.today ? Theme.textOn(me.tint) : me.ink; opacity: cell.over ? .5 : 1 }
            }
        }
    } }

    Component { id: letters; Item {
        readonly property real k: Math.min(width / (me.size === "s" ? 338 : 454), height / (me.size === "s" ? 110 : 228))
        readonly property real t: (me.size === "s" ? 30 : 58) * k
        WidgetWord { id: a; anchors.horizontalCenter: parent.horizontalCenter; y: (parent.height - base - gap - b.base) / 2; readonly property real gap: parent.t * .62; text: me.weekday; family: me.face("serif"); weight: me.weight("serif"); color: me.ink; like: "H"; tall: parent.t; most: parent.width - 12 }
        WidgetWord { id: b; anchors.horizontalCenter: parent.horizontalCenter; y: a.y + a.base + a.gap; text: me.both; family: me.face("serif"); weight: me.weight("serif"); italic: true; color: me.tint; like: "H"; tall: parent.t * .78; most: parent.width - 12 }
    } }
}
