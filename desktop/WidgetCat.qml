import QtQuick
import QtQuick.Shapes
import "I18n.js" as T

// A cat that knows what time it is. Its tail swings once when the minute changes and when the pointer comes; in between nothing runs; at night it sleeps. Without animations it sits still.
Widget {
    id: me
    readonly property date now: Widgets.now
    readonly property int hour: now.getHours()
    readonly property bool sleeps: !sample && (hour >= 23 || hour < 6)
    readonly property bool twelve: /a/i.test(Qt.locale().timeFormat(Locale.ShortFormat))
    readonly property string clock: twelve ? (hour % 12 || 12) + ":" + String(now.getMinutes()).padStart(2, "0") : Qt.locale().toString(now, Qt.locale().timeFormat(Locale.ShortFormat))
    readonly property color fur: ink
    readonly property color eye: Theme.material.mix(tint, back, .45)
    uses: true
    words: T.tr(sleeps ? "The cat sleeps" : "The cat says it is") + " " + clock
    more: parts.entries
    WidgetParts { id: parts; of: me; all: [["time", T.tr("Time")], ["swing", T.tr("Movement")]] }
    readonly property bool moves: !sample && parts.has("swing") && Theme.quick > 0
    function hit() { if (moves) swing.start() }
    onNowChanged: if (seen && moves) swing.start()
    HoverHandler { id: over; enabled: !me.sample; onHoveredChanged: if (hovered && me.moves) swing.start() }
    Item {
        id: cat
        readonly property real k: Math.min(parent.width, parent.height) / 104
        width: 100; height: 100; x: (parent.width - 100) / 2; y: (parent.height - 100) / 2; scale: k
        component Drawn: Shape { id: sh; property string path; property color ink: me.fur; preferredRendererType: Shape.CurveRenderer; ShapePath { strokeColor: "transparent"; strokeWidth: -1; fillColor: sh.ink; PathSvg { path: sh.path } } }
        component Pen: Shape { id: pn; property string path; property color ink: me.fur; property real thick: 2; preferredRendererType: Shape.CurveRenderer; ShapePath { strokeColor: pn.ink; strokeWidth: pn.thick; capStyle: ShapePath.RoundCap; joinStyle: ShapePath.RoundJoin; fillColor: "transparent"; PathSvg { path: pn.path } } }
        Pen { id: tail; thick: 7.5; path: "M70 91C88 95 95 84 91 72C88 63 92 57 97 58"; transform: Rotation { id: turn; origin { x: 72; y: 91 } angle: 0 } }
        Drawn { path: "M50 40C67 40 77 62 78 84C78.5 93 74 96.500 67 96.500L33 96.500C26 96.500 21.500 93 22 84C23 62 33 40 50 40Z" }
        // the head leans a little when it sleeps
        Item { width: 100; height: 100; transform: Rotation { origin { x: 50; y: 44 } angle: me.sleeps ? -7 : 0 }
            Drawn { path: "M29.500 27L29 8.500C29 5.500 31.500 4.700 33.500 6.500L43 14.200C47.500 13 52.500 13 57 14.200L66.500 6.500C68.500 4.700 71 5.500 71 8.500L70.500 27C73.500 40 63 47 50 47C37 47 26.500 40 29.500 27Z" }
            Drawn { ink: Qt.alpha(me.eye, .75); path: "M32.800 19L32.500 11.800L38.300 16.300Z M67.200 19L67.500 11.800L61.700 16.300Z" }
            Repeater { model: me.sleeps ? 0 : [40.5, 59.5]
                Item { required property real modelData; x: modelData - 5.500; y: 23.500; width: 11; height: 11; transform: Scale { origin.y: 5.500; yScale: lid.open }
                    WidgetRound { anchors.fill: parent; color: me.eye } WidgetRound { x: 3.900; y: 1.300; width: 3.200; height: 8.400; color: me.fur } } }
            Pen { visible: me.sleeps; thick: 1.700; ink: me.back; path: "M35.500 29Q40.500 33 45 29M55 29Q59.500 33 64.500 29" }
            Drawn { ink: me.back; path: "M48 36.200L52 36.200Q52 38 50 39.200Q48 38 48 36.200Z" }
            Pen { thick: .9; ink: Qt.alpha(me.back, .6); path: "M34 36L24 34.500M34 38.500L25 40.500M66 36L76 34.500M66 38.500L75 40.500" }
        }
        QtObject { id: lid; property real open: 1 }
        Drawn { ink: Qt.alpha(me.back, .16); path: "M43 96.500C43 91.500 38 90 35.500 92C33.500 93.500 33.500 96.500 33.500 96.500ZM57 96.500C57 91.500 62 90 64.500 92C66.500 93.500 66.500 96.500 66.500 96.500Z" }
        WidgetWord { x: 50 - implicitWidth / 2; y: me.look === "dial" ? -200 : 64; visible: me.look !== "dial" && parts.has("time"); text: me.clock; like: "0"; tall: 13.500; most: 43; family: me.face("grotesk"); weight: Math.max(800, me.weight("grotesk")); color: me.back }
        WidgetDial { visible: me.look === "dial" && parts.has("time"); x: 32; y: 51; width: 36; time: me.now; ink: me.back; tint: me.eye; paper: me.fur }
        // once to and fro in two seconds, 25 pictures in each: smooth enough for a tail, and far fewer than the screen could show
        Timer {
            id: swing; property int step: 0
            interval: 40; repeat: true
            onTriggered: { step++; const t = Math.min(1, step / 50); turn.angle = 14 * Math.sin(t * 2 * Math.PI) * (1 - t * .45); lid.open = me.sleeps ? 1 : step < 7 ? [.6, .15, .05, .15, .6, 1][step - 1] : 1; if (t === 1) { stop(); step = 0; turn.angle = 0 } }
        }
    }
}
