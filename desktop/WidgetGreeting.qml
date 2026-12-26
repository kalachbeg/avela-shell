import QtQuick
import "I18n.js" as T

// A word for the time of day, the name, and what day and weather it is.
Widget {
    id: me
    readonly property var here: Qt.locale()
    readonly property date now: Widgets.now
    readonly property int hour: now.getHours()
    readonly property string hello: T.tr(hour < 5 ? "Good night" : hour < 12 ? "Good morning" : hour < 18 ? "Good afternoon" : "Good evening")
    readonly property string who: { const n = (Login.fullName.trim().split(/\s+/)[0] || Cal.big(user)).slice(0, 30); return n }
    readonly property string user: Theme.home.split("/").pop()
    readonly property string day: Cal.big(here.dayName(now.getDay())) + " " + here.toString(now, here.dateFormat(Locale.LongFormat).replace(/'(den|de|den )' ?/g, "").replace(/d{3,4}[^dMy']*|[,\s]*('de' )?y+('[^']*')?\.?/g, "").trim() || "d MMMM")
    // the weather only when it is wanted and a town was chosen
    readonly property bool asks: seen && !sample && !!Forecast.town && parts.has("weather")
    onAsksChanged: Forecast.eyes += asks ? 1 : -1
    Component.onDestruction: if (asks) Forecast.eyes--
    readonly property string sky: !parts.has("weather") && !sample ? "" : Forecast.town && Forecast.st.now ? Forecast.degrees(Forecast.st.now.t) + " " + Forecast.words(Forecast.st.now.code) : sample ? Forecast.degrees(8) + " " + Forecast.words(1) : ""
    readonly property bool named: parts.has("name") && who !== ""
    readonly property string line: [parts.has("date") ? day : "", sky].filter(t => t).join("  ·  ")
    uses: true
    more: parts.entries
    WidgetParts { id: parts; of: me; all: [["name", T.tr("Name")], ["date", T.tr("Date")], ["weather", T.tr("Weather")]]; usual: ["name", "date"] }
    words: hello + (named ? ", " + who : "") + ". " + line
    function hit() { if (!sample) Ui.toggle("history", screen) }
    Loader { anchors { fill: parent; margins: me.plate ? 20 : 6 } sourceComponent: ({ fine: fine, loud: loud, hand: hand })[me.look] ?? fine }

    component Under: Text {
        property real k: 1
        text: me.line; color: me.dim; font.pixelSize: Math.max(12, 18 * k); font.weight: Font.Medium; elide: Text.ElideRight; textFormat: Text.PlainText
    }
    Component { id: fine; Item {
        readonly property real t: height * (me.size === "s" ? .27 : .2)
        readonly property real all: a.base + (me.named ? b.base + t * .5 : 0) + (low.visible ? t * .7 + low.height : 0)
        WidgetWord { id: a; anchors.horizontalCenter: parent.horizontalCenter; y: (parent.height - parent.all) / 2; text: me.hello + (me.named ? "," : ""); family: me.face("serif"); weight: me.weight("serif"); color: me.ink; like: "H"; tall: parent.t; most: parent.width }
        WidgetWord { id: b; anchors.horizontalCenter: parent.horizontalCenter; y: a.y + a.base + parent.t * .5; visible: me.named; text: me.named ? me.who : " "; family: me.face("serif"); weight: me.weight("serif"); italic: true; color: me.tint; like: "H"; tall: parent.t; most: parent.width }
        Under { id: low; visible: me.size !== "s" && me.line !== ""; k: parent.height / 216; width: Math.min(implicitWidth, parent.width); anchors.horizontalCenter: parent.horizontalCenter; y: (me.named ? b.y + b.base : a.y + a.base) + parent.t * .7 }
    } }
    // very large and close together, from the left edge
    Component { id: loud; Item {
        readonly property var parts: { const i = me.hello.lastIndexOf(" "); return [...(me.size === "s" || i < 0 ? [me.hello] : [me.hello.slice(0, i), me.hello.slice(i + 1)]), ...(me.named ? [me.who] : [])] }
        readonly property real room: height - (low.visible ? low.height + 12 : 0)
        readonly property real t: room / (parts.length * 1.26)
        Column {
            y: 2; spacing: parent.t * .26
            Repeater { model: parent.parent.parts; WidgetWord { required property string modelData; required property int index; text: modelData; family: me.face("grotesk"); weight: Math.max(800, me.weight("grotesk")); color: me.named && index === parent.parent.parts.length - 1 ? me.tint : me.ink; like: "H"; tall: parent.parent.t; most: me.width - 16; tight: -.045 } }
        }
        Under { id: low; visible: me.size !== "s" && me.line !== ""; k: parent.height / 216; width: parent.width; anchors.bottom: parent.bottom }
    } }
    Component { id: hand; Item {
        readonly property real t: height * (me.size === "s" ? .36 : .25)
        WidgetWord { id: a; anchors.horizontalCenter: parent.horizontalCenter; y: (parent.height - base - (low.visible ? low.height + parent.t * .8 : 0)) / 2; text: me.hello + (me.named ? " " + me.who : ""); family: me.face("hand"); weight: me.weight("hand"); color: me.ink; like: "H"; tall: parent.t; most: parent.width - 8; tight: 0
            Rectangle { x: parent.width * .02; y: parent.base + 13 * me.height / 228; width: parent.width * .96; height: Math.max(2, me.height * .014); radius: height / 2; rotation: -.8; color: me.tint; antialiasing: true } }
        Under { id: low; visible: me.size !== "s" && me.line !== ""; k: parent.height / 216; width: Math.min(implicitWidth, parent.width); anchors.horizontalCenter: parent.horizontalCenter; y: a.y + a.base + parent.t * .85 }
    } }
}
