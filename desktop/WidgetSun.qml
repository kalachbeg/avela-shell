import QtQuick
import QtQuick.Shapes
import "I18n.js" as T
import "Sky.js" as Sky

// The way of the sun over the town of the forecast, or the moon of tonight. All of it is calculated here.
Widget {
    id: me
    readonly property var here: T.here()
    readonly property date now: Widgets.now
    readonly property var town: Forecast.town ?? (sample ? { name: T.tr("Your town"), latitude: 52.5, longitude: 13.4 } : null)
    readonly property bool path: look === "arc"
    readonly property var light: town ? Sky.day(new Date(now.getFullYear(), now.getMonth(), now.getDate(), 12).getTime(), town.latitude, town.longitude) : null
    readonly property real moon: Sky.moon(now.getTime())
    readonly property string name: T.tr(Sky.phase(moon))
    readonly property int toFull: { const d = new Date(Sky.full(now.getTime())); return Math.round((Date.UTC(d.getFullYear(), d.getMonth(), d.getDate()) - Date.UTC(now.getFullYear(), now.getMonth(), now.getDate())) / 864e5) }
    readonly property string next: toFull === 0 ? T.tr("Full moon today") : toFull === 1 ? T.tr("Full moon tomorrow") : T.tr("Full moon in %1 days").replace("%1", toFull)
    readonly property string daylight: !light ? "" : light.long === 0 ? T.tr("The sun stays down") : light.long === 1440 ? T.tr("The sun stays up") : T.tr("%1 h %2 min of daylight").replace("%1", Math.floor(light.long / 60)).replace("%2", light.long % 60)
    function clock(t) { return here.toString(new Date(t), here.timeFormat(Locale.ShortFormat)) }
    uses: true
    more: parts.entries
    WidgetParts { id: parts; of: me; all: me.path ? [["light", T.tr("Length of the day")], ["times", T.tr("Sunrise and sunset")]] : [["next", T.tr("Next full moon")]]; usual: ["light", "times", "next"] }
    words: path ? town ? (light.rise ? T.tr("Sunrise") + " " + clock(light.rise) + ", " + T.tr("Sunset") + " " + clock(light.set) + ". " : "") + daylight : T.tr("Choose a town") : name + ", " + next
    function hit() { if (!sample) Ui.toggle("history", screen) }
    Loader { anchors.fill: parent; sourceComponent: me.path ? me.town ? arc : ask : me.look === "open" ? big : side }
    Component { id: ask; Item { WidgetAsk { of: me; icon: "weather-clear"; text: T.tr("Choose a town") } } }

    Component { id: arc; Item {
        id: sky
        readonly property bool wide: me.size === "m"
        readonly property real begin: wide ? 52 : 50
        readonly property real tall: height - begin - 58
        readonly property real start: new Date(me.now.getFullYear(), me.now.getMonth(), me.now.getDate()).getTime()
        readonly property var heights: { const r = []; for (let i = 0; i <= 48; i++) r.push(Sky.height(start + i * 18e5, me.town.latitude, me.town.longitude)); return r }
        readonly property real high: Math.max(12, ...heights)
        readonly property real low: Math.min(-12, ...heights)
        function at(h) { return (high - h) / (high - low) * tall }
        readonly property real zero: at(-.833)
        readonly property real part: (me.now.getTime() - start) / 864e5
        readonly property real hy: at(Sky.height(me.now.getTime(), me.town.latitude, me.town.longitude))
        readonly property bool up: hy <= zero
        readonly property string line: heights.map((h, i) => (i ? "L" : "M") + (i / 48 * field.width).toFixed(1) + " " + at(h).toFixed(1)).join("")
        Text { id: title; x: 20; y: 15; width: parent.width - 40; text: me.town.name; color: me.ink; font.family: me.face("grotesk"); font.variableAxes: me.axes("grotesk", Font.Bold); font.pixelSize: 16; font.weight: Font.Bold; elide: Text.ElideRight; textFormat: Text.PlainText; readonly property real free: width - implicitWidth }
        Text { visible: parts.has("light") && sky.wide && title.free > implicitWidth + 12; anchors { right: parent.right; rightMargin: 20; baseline: title.baseline } text: me.daylight; color: me.dim; font.pixelSize: 13 }
        component Way: Shape { width: field.width; height: sky.tall; preferredRendererType: Shape.CurveRenderer }
        Item {
            id: field; x: 20; y: sky.begin; width: parent.width - 40; height: sky.tall
            // above the line it is day
            Item { width: parent.width; height: sky.zero; clip: true
                Way { ShapePath { strokeColor: "transparent"; strokeWidth: -1; fillColor: Qt.alpha(me.tint, .2); PathSvg { path: sky.line + "L" + field.width + " " + sky.tall + "L0 " + sky.tall + "Z" } } }
                Way { ShapePath { strokeColor: me.tint; strokeWidth: 3; fillColor: "transparent"; joinStyle: ShapePath.RoundJoin; PathSvg { path: sky.line } } }
            }
            Item { y: sky.zero; width: parent.width; height: sky.tall - y + 2; clip: true
                Way { y: -sky.zero; ShapePath { strokeColor: Qt.alpha(me.ink, .25); strokeWidth: 2; fillColor: "transparent"; joinStyle: ShapePath.RoundJoin; PathSvg { path: sky.line } } } }
            Rectangle { y: sky.zero - .5; width: parent.width; height: 1; color: Qt.alpha(me.ink, .3) }
            Rectangle { x: sky.part * field.width - width / 2; y: sky.hy - height / 2; width: 28; height: 28; radius: 14; visible: sky.up; color: Qt.alpha(me.tint, .28) }
            Rectangle { x: sky.part * field.width - width / 2; y: sky.hy - height / 2; width: 15; height: 15; radius: 7.5; color: sky.up ? me.tint : me.back; border { width: 2.5; color: sky.up ? me.ink : Qt.alpha(me.ink, .7) } }
        }
        component Time: Column {
            property string name; property var at; property bool end: false
            anchors { bottom: parent.bottom; bottomMargin: 14 }
            Text { anchors.right: parent.end ? parent.right : undefined; text: parent.name; color: me.dim; font.pixelSize: 12 }
            Text { anchors.right: parent.end ? parent.right : undefined; text: parent.at ? me.clock(parent.at) : ""; color: me.ink; font.family: me.face("grotesk"); font.variableAxes: me.axes("grotesk", Font.Bold); font.pixelSize: 17; font.weight: Font.Bold }
        }
        Time { visible: !!me.light.rise && parts.has("times"); x: 20; name: T.tr("Sunrise"); at: me.light.rise }
        Time { visible: !!me.light.set && parts.has("times"); anchors { right: parent.right; rightMargin: 20 } end: true; name: T.tr("Sunset"); at: me.light.set }
        Text { visible: !me.light.rise; anchors { bottom: parent.bottom; bottomMargin: 18 } x: 20; width: parent.width - 40; text: me.daylight; color: me.ink; font.pixelSize: 14; font.weight: Font.DemiBold; elide: Text.ElideRight }
    } }

    component Moon: WidgetMoon { at: me.moon; south: (me.town?.latitude ?? 1) < 0; ink: me.ink; back: me.back }
    Component { id: side; Item {
        readonly property bool wide: me.size === "m"
        Moon { id: disc; x: parent.wide ? 16 : (parent.width - width) / 2; y: parent.wide ? 16 : 20; width: parent.wide ? parent.height - 32 : parent.height - 98 }
        Column {
            x: parent.wide ? disc.x + disc.width + 18 : 12; width: parent.width - x - 12; y: parent.wide ? (parent.height - height) / 2 : disc.y + disc.height + 14; spacing: 2
            Text { width: parent.width; horizontalAlignment: disc.parent.wide ? Text.AlignLeft : Text.AlignHCenter; text: me.name; color: me.ink; font.family: me.face("grotesk"); font.variableAxes: me.axes("grotesk", Font.Bold); font.pixelSize: disc.parent.wide ? 20 : 17; font.weight: Font.Bold; fontSizeMode: Text.HorizontalFit; minimumPixelSize: 12; elide: Text.ElideRight }
            Text { width: parent.width; horizontalAlignment: disc.parent.wide ? Text.AlignLeft : Text.AlignHCenter; visible: parts.has("next"); text: me.next; color: me.dim; font.pixelSize: 13; elide: Text.ElideRight }
        }
    } }
    Component { id: big; Item {
        readonly property real k: height / 346
        Moon { id: disc; anchors.horizontalCenter: parent.horizontalCenter; y: 10 * parent.k; width: 236 * parent.k }
        WidgetWord { id: word; anchors.horizontalCenter: parent.horizontalCenter; y: 270 * parent.k; text: me.name; like: "H"; tall: Math.max(13, 24 * parent.k); most: parent.width - 8; family: me.face("serif"); weight: me.weight("serif"); color: me.ink }
        Text { anchors.horizontalCenter: parent.horizontalCenter; y: word.y + word.base + 10 * parent.k; visible: me.size === "m" && parts.has("next"); text: me.next; color: me.dim; font.pixelSize: 15 }
    } }
}
