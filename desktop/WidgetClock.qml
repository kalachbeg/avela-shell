import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import "I18n.js" as T
import "Words.js" as Words

// The clock in sixteen designs. It is drawn anew once a minute, with the second hand once a second.
Widget {
    id: me
    readonly property var here: T.here()
    readonly property date now: Widgets.now
    readonly property string form: here.timeFormat(Locale.ShortFormat)
    readonly property bool twelve: /a/i.test(form)
    readonly property string sep: form.includes(".") && !form.includes(":") ? "." : ":"
    readonly property string hour: twelve ? String(now.getHours() % 12 || 12) : /HH/.test(form) ? two(now.getHours()) : String(now.getHours())
    readonly property string minute: two(now.getMinutes())
    readonly property string half: twelve ? now.getHours() < 12 ? here.amText : here.pmText : ""
    // the long date of the language, without the year
    readonly property string date: { const f = here.dateFormat(Locale.LongFormat).replace(/'(den|de|den )' ?/g, "").replace(/[,\s]*(\/|-)?\s*y+('[^']*')?\.?[,\s]*/g, (m, a, b, i, all) => i > 0 && i + m.length < all.length ? " " : ""); return Cal.big(here.toString(now, f).trim()) }
    readonly property string weekday: Cal.big(here.dayName(now.getDay()))
    function two(n) { return String(n).padStart(2, "0") }
    uses: true; seconds: look === "hands" && it.seconds === true
    words: here.toString(now, form) + ", " + date
    more: look === "hands" ? [{ text: T.tr("Second hand"), on: it.seconds === true, run: () => change({ seconds: !(it.seconds === true) }) }] : []
    function hit() { if (!sample) Ui.toggle("history", screen) }
    Loader { id: face; anchors.centerIn: parent; sourceComponent: ({ thin: thin, lines: lines, serif: serif, fine: fine, hands: hands, dial: quiet, square: square, station: station })[me.look] ?? null }
    // these are drawn at their natural size and fitted as a whole
    Fit { anchors { fill: parent; margins: me.plate ? me.size === "s" ? 16 : 24 : 2 } visible: !face.sourceComponent; Loader { sourceComponent: ({ tall: tall, dots: dots, pill: pill, today: today, column: column, cut: cut, slice: slice, words: written })[me.look] ?? null } }
    readonly property real pad: Widgets.trait(it, "round") || look === "square" || look === "station" ? 0 : plate ? 36 : 4
    // everything is drawn for the middle size and grows or shrinks with the room there is
    readonly property real k: Math.min((width - pad) / Math.max(1, face.item?.wants.width ?? 1), (height - pad * .8) / Math.max(1, face.item?.wants.height ?? 1))

    // a chosen lettering may run wider than the design was drawn for, and is then made to fit the frame
    function fit(wide) { return it.face ? Math.min(1, (width - Math.max(pad, 12)) / Math.max(1, wide)) : 1 }

    component Line: Text { font.family: me.face(); font.variableAxes: me.axes(undefined, 500); color: me.ink; textFormat: Text.PlainText; renderType: Text.CurveRendering; anchors.horizontalCenter: parent.horizontalCenter }

    // our own numerals, or those of the lettering that was chosen
    component Numerals: Item {
        id: n
        property string text; property real size; property real weight; property color color: me.ink
        readonly property bool ours: !me.it.face
        implicitWidth: ours ? own.width : other.implicitWidth; implicitHeight: size
        Digits { id: own; visible: n.ours; text: n.ours ? n.text : ""; size: n.size; weight: n.weight; color: n.color }
        Figure { id: other; visible: !n.ours; text: n.ours ? "" : n.text; size: n.size; steady: true; family: me.face(); weight: n.weight < .1 && ["plain", "grotesk", "tall", "wide", "mono"].includes(me.it.face) ? 300 : me.weight(); color: n.color }
    }
    Component { id: thin; Column {
        readonly property size wants: Qt.size(440, 214)
        spacing: 22 * me.k; scale: me.fit(Math.max(implicitWidth, big.width + (half.visible ? 2 * (half.width + 10 * me.k) : 0)))
        Item {
            anchors.horizontalCenter: parent.horizontalCenter; width: big.width; height: big.height
            Numerals { id: big; text: me.hour + ":" + me.minute; size: 142 * me.k; weight: .05; color: me.ink }
            Text { id: half; visible: me.twelve; anchors { left: big.right; leftMargin: 10 * me.k; bottom: big.bottom } text: me.half; color: me.dim; font.pixelSize: 22 * me.k }
        }
        Line { text: me.date; font.pixelSize: Math.max(12, 24 * me.k); font.weight: Font.Normal; font.letterSpacing: .4 * me.k }
    } }

    Component { id: lines; Column {
        readonly property size wants: Qt.size(280, 326)
        spacing: 14 * me.k; scale: me.fit(implicitWidth)
        Numerals { anchors.horizontalCenter: parent.horizontalCenter; text: me.hour; size: 140 * me.k; weight: .19; color: me.ink }
        Numerals { anchors.horizontalCenter: parent.horizontalCenter; text: me.minute; size: 140 * me.k; weight: .19; color: me.tint }
        Line { visible: me.size !== "s"; topPadding: 4 * me.k; text: me.weekday + " " + me.now.getDate(); font.pixelSize: 19 * me.k; font.weight: Font.DemiBold }
    } }

    Component { id: serif; Column {
        readonly property size wants: Qt.size(440, 206)
        spacing: -14 * me.k; scale: me.fit(implicitWidth)
        Line { text: me.hour + me.sep + me.minute; font.family: me.it.face ? me.face() : "Noto Serif Display"; font.variableAxes: me.axes(undefined, 500); font.weight: Font.Light; font.pixelSize: 158 * me.k; font.letterSpacing: -2 * me.k; font.features: ({ "lnum": 1 }); lineHeight: .92 }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter; spacing: 14 * me.k
            Rectangle { width: 34 * me.k; height: Math.max(1, me.k); anchors.verticalCenter: parent.verticalCenter; color: me.tint }
            Text { text: me.date; color: me.ink; font.family: me.it.face ? me.face() : "Noto Serif Display"; font.variableAxes: me.axes(undefined, 500); font.italic: true; font.pixelSize: Math.max(12, 24 * me.k); renderType: Text.CurveRendering }
            Rectangle { width: 34 * me.k; height: Math.max(1, me.k); anchors.verticalCenter: parent.verticalCenter; color: me.tint }
        }
    } }

    Component { id: fine; Column {
        readonly property size wants: Qt.size(440, 206)
        spacing: 24 * me.k; scale: me.fit(implicitWidth)
        Figure { anchors.horizontalCenter: parent.horizontalCenter; text: me.hour + me.sep + me.minute; steady: true; size: 122 * me.k; spacing: -.02; family: me.face("serif"); weight: me.weight("serif"); color: me.ink }
        Line { text: me.date; font { family: me.face("serif"); variableAxes: me.axes("serif", 500); italic: true; pixelSize: Math.max(13, 30 * me.k) } }
    } }

    // words differ in length, but the letters keep one size nearly all day
    Component { id: written; Item {
        readonly property var both: Words.time(me.now.getHours(), me.now.getMinutes(), me.here.name, me.twelve)
        implicitWidth: Math.max(400, first.implicitWidth, second.implicitWidth); implicitHeight: 232
        Figure { id: first; anchors.horizontalCenter: parent.horizontalCenter; y: 6; text: Cal.big(parent.both[0]); size: 62; spacing: -.02; family: me.it.face ? me.face() : "Noto Serif Display"; weight: me.it.face ? me.weight() : Font.DemiBold; color: me.ink }
        Figure { id: second; anchors.horizontalCenter: parent.horizontalCenter; y: 98; text: parent.both[1]; size: 62; spacing: -.02; italic: true; family: me.it.face ? me.face() : "Noto Serif Display"; weight: me.it.face ? me.weight() : Font.Light; color: me.tint }
        Text { anchors.horizontalCenter: parent.horizontalCenter; y: 200; text: me.date; color: me.ink; renderType: Text.CurveRendering; font { family: me.face(); variableAxes: me.axes(undefined, 500); pixelSize: 22; weight: Font.Medium } }
    } }

    Component { id: hands; Item {
        id: dial
        readonly property size wants: Qt.size(320, 320)
        readonly property real r: 160 * me.k
        readonly property real s: me.now.getSeconds()
        readonly property real m: me.now.getMinutes() + (me.seconds ? s / 60 : 0)
        width: 2 * r; height: width
        Repeater {
            model: 60
            Rectangle {
                required property int index
                readonly property bool five: index % 5 === 0
                visible: five || me.size !== "s"; width: Math.max(1, (index % 15 === 0 ? 4 : five ? 2.6 : 1.2) * me.k); height: (index % 15 === 0 ? 20 : five ? 13 : 6) * me.k; radius: width / 2; color: me.ink; opacity: five ? .95 : .5
                x: dial.r - width / 2; y: 13 * me.k; antialiasing: true; transform: Rotation { origin { x: width / 2; y: dial.r - 13 * me.k } angle: index * 6 }
            }
        }
        Text { visible: me.size !== "s"; anchors.horizontalCenter: parent.horizontalCenter; y: dial.r * 1.36; text: me.here.dayName(me.now.getDay(), Locale.ShortFormat).replace(".", "") + " " + me.now.getDate(); color: me.dim; font.pixelSize: 17 * me.k; font.weight: Font.DemiBold; renderType: Text.CurveRendering }
        component Hand: Rectangle {
            property real turn; property real wide; property real extent; property real tail: 0
            width: wide * me.k; height: (extent + tail) * me.k; radius: width / 2; antialiasing: true; x: dial.r - width / 2; y: dial.r - extent * me.k
            transform: Rotation { origin { x: width / 2; y: extent * me.k } angle: turn }
        }
        Hand { turn: me.now.getHours() % 12 * 30 + dial.m / 2; wide: 11; extent: 80; tail: 14; color: me.ink }
        Hand { turn: dial.m * 6; wide: 7; extent: 120; tail: 14; color: me.ink }
        Hand { visible: me.seconds; turn: dial.s * 6; wide: 2; extent: 132; tail: 26; color: me.tint }
        Rectangle { anchors.centerIn: parent; width: 15 * me.k; height: width; radius: width / 2; color: me.tint; border { width: 2.5 * me.k; color: me.ink } }
    } }

    // ---- a dial with nothing on it but the quarter hours
    Component { id: quiet; Item {
        id: plain
        readonly property size wants: Qt.size(320, 320)
        readonly property real m: me.now.getMinutes()
        width: 320 * me.k; height: width
        Repeater { model: 4; Rectangle { required property int index; width: (index ? 7 : 13) * me.k; height: width; radius: width / 2; color: index ? me.dim : me.tint; antialiasing: true; x: plain.width / 2 + Math.sin(index * Math.PI / 2) * 132 * me.k - width / 2; y: plain.width / 2 - Math.cos(index * Math.PI / 2) * 132 * me.k - height / 2 } }
        component Stick: Rectangle { property real turn; property real extent; width: 17 * me.k; height: extent * me.k + width / 2; radius: width / 2; antialiasing: true; x: plain.width / 2 - width / 2; y: plain.width / 2 - extent * me.k; transform: Rotation { origin { x: 8.5 * me.k; y: extent * me.k } angle: turn } }
        Stick { turn: plain.m * 6; extent: 112; color: Qt.alpha(me.ink, me.ground === "none" ? .55 : .36) }
        Stick { turn: me.now.getHours() % 12 * 30 + plain.m / 2; extent: 70; color: me.ink }
        Rectangle { anchors.centerIn: parent; width: 7 * me.k; height: width; radius: width / 2; color: me.back }
    } }

    // ---- a poster: hours over minutes, as tall as they get, the day set along the side
    Component { id: tall; Item {
        implicitWidth: Math.max(h.implicitWidth, m.implicitWidth) + (side.visible ? 62 : 0); implicitHeight: 2 * 200 + 22
        Figure { id: h; text: me.two(+me.hour); steady: true; size: 200; family: me.face("tall"); weight: me.weight("tall"); color: me.ink }
        Figure { id: m; y: 222; text: me.minute; steady: true; size: 200; family: me.face("tall"); weight: me.weight("tall"); color: me.tint }
        Text {
            id: side; visible: me.size !== "s"; text: (me.weekday + "  " + me.now.getDate() + "  " + me.here.monthName(me.now.getMonth())).toUpperCase(); color: me.ink; renderType: Text.CurveRendering; transformOrigin: Item.TopLeft; rotation: 90
            x: parent.implicitWidth; y: 0; width: 422; horizontalAlignment: Text.AlignJustify; font { family: me.face("tall"); variableAxes: me.axes("tall", Font.DemiBold); weight: Font.DemiBold; pixelSize: 34; letterSpacing: 2.4 } fontSizeMode: Text.HorizontalFit; minimumPixelSize: 20
        }
    } }

    // ---- a sign of small lamps
    Component { id: dots; Column {
        spacing: 26
        Row {
            anchors.horizontalCenter: parent.horizontalCenter; spacing: 26
            Figure { text: me.hour; steady: true; size: 128; family: me.face("dots"); weight: me.weight("dots"); color: me.ink }
            Column { anchors.verticalCenter: parent.verticalCenter; spacing: 28; Repeater { model: 2; Rectangle { width: 17; height: 17; radius: 8.5; color: me.tint } } }
            Figure { text: me.minute; steady: true; size: 128; family: me.face("dots"); weight: me.weight("dots"); color: me.ink }
        }
        Text { visible: me.size !== "s"; anchors.horizontalCenter: parent.horizontalCenter; text: (me.here.dayName(me.now.getDay(), Locale.ShortFormat).replace(".", "") + " " + me.now.getDate() + " " + me.here.monthName(me.now.getMonth(), Locale.ShortFormat).replace(".", "")).toUpperCase(); color: me.tint; renderType: Text.CurveRendering; font { family: me.face("dots"); variableAxes: me.axes("dots", me.weight("dots")); weight: me.weight("dots"); pixelSize: 40; letterSpacing: 5 } }
    } }

    // ---- two capsules, the hour filled
    Component { id: pill; Column {
        id: caps
        spacing: 24
        component Capsule: Rectangle {
            property string text; property color pen
            width: 236; height: 148; radius: 74
            Figure { anchors.centerIn: parent; text: parent.text; steady: true; size: 74; family: me.face("wide"); weight: me.weight("wide"); color: parent.pen }
        }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter; spacing: 12
            Capsule { text: me.two(+me.hour); color: me.tint; pen: Ground.apart(Theme.material.light(me.tint), Theme.material.light(me.back)) > Ground.apart(Theme.material.light(me.tint), Theme.material.light(me.ink)) ? me.back : me.ink }
            Capsule { text: me.minute; color: Qt.alpha(me.ink, .12); border { width: 4; color: Qt.alpha(me.ink, me.ground === "none" ? .85 : .3) } pen: me.ink }
        }
        Text { visible: me.size !== "s"; anchors.horizontalCenter: parent.horizontalCenter; text: me.date; color: me.ink; renderType: Text.CurveRendering; font { family: me.face("wide"); variableAxes: me.axes("wide", Font.Normal); weight: Font.Normal; pixelSize: 23 } }
    } }

    // ---- the day in large letters, date and time on one line below
    Component { id: today; Column {
        spacing: 20
        Figure { text: me.weekday; size: 74; spacing: -.03; family: me.face("grotesk"); weight: me.weight("grotesk"); color: me.ink }
        Row {
            spacing: 14
            Text { id: d; text: me.now.getDate() + " " + me.here.monthName(me.now.getMonth()); color: me.ink; renderType: Text.CurveRendering; font { family: me.face("grotesk"); variableAxes: me.axes("grotesk", Font.Medium); weight: Font.Medium; pixelSize: 31; letterSpacing: -.4 } }
            Rectangle { width: 7; height: 7; radius: 3.5; color: me.tint; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 2 }
            Text { text: me.here.toString(me.now, me.form); color: me.tint; renderType: Text.CurveRendering; font { family: me.face("grotesk"); variableAxes: me.axes("grotesk", Font.DemiBold); weight: Font.DemiBold; pixelSize: 31; letterSpacing: -.4; features: ({ "tnum": 1 }) } }
        }
    } }

    // ---- narrow, for the edge of the screen
    Component { id: column; Column {
        spacing: 15
        Figure { anchors.horizontalCenter: parent.horizontalCenter; text: me.two(+me.hour); steady: true; size: 62; family: me.face("grotesk"); weight: me.weight("grotesk"); color: me.ink }
        Figure { anchors.horizontalCenter: parent.horizontalCenter; text: me.minute; steady: true; size: 62; family: me.face("grotesk"); weight: 300; color: me.ink }
        Rectangle { anchors.horizontalCenter: parent.horizontalCenter; width: 26; height: 4; radius: 2; color: me.tint }
        Column {
            anchors.horizontalCenter: parent.horizontalCenter; spacing: -2
            Text { anchors.horizontalCenter: parent.horizontalCenter; text: me.here.dayName(me.now.getDay(), Locale.ShortFormat).replace(".", "").toUpperCase(); color: me.tint; renderType: Text.CurveRendering; font { family: me.face("grotesk"); variableAxes: me.axes("grotesk", Font.DemiBold); weight: Font.DemiBold; pixelSize: 19; letterSpacing: 1.4 } }
            Text { anchors.horizontalCenter: parent.horizontalCenter; text: me.now.getDate(); color: me.ink; renderType: Text.CurveRendering; font { family: me.face("grotesk"); variableAxes: me.axes("grotesk", Font.DemiBold); weight: Font.DemiBold; pixelSize: 26 } }
        }
    } }

    // ---- letters with a stroke cut out of each, far apart
    // "gaps": lines that are taken away from what is in it
    component Cut: Item {
        id: c
        default property alias content: whole.data
        property alias gaps: lines.data
        implicitWidth: whole.children[0]?.implicitWidth ?? 0; implicitHeight: whole.children[0]?.implicitHeight ?? 0
        Item { id: whole; anchors.fill: parent; layer { enabled: true; smooth: true; textureSize: Qt.size(Math.ceil(width * me.sharp), Math.ceil(height * me.sharp)) } visible: false }
        Item { id: lines; anchors.fill: parent; layer { enabled: true; smooth: true; textureSize: Qt.size(Math.ceil(width * me.sharp), Math.ceil(height * me.sharp)) } visible: false }
        MultiEffect { anchors.fill: parent; source: whole; maskEnabled: true; maskSource: lines; maskInverted: true; maskThresholdMin: .5; maskSpreadAtMin: 1 }
    }
    readonly property real sharp: 1.5
    Component { id: cut; Column {
        id: letters
        readonly property string text: me.weekday.toLocaleUpperCase(me.here)
        spacing: 26
        Cut {
            anchors.horizontalCenter: parent.horizontalCenter
            Row { spacing: 34; leftPadding: 6; rightPadding: 6; topPadding: 16; bottomPadding: 14; Repeater { id: each; model: letters.text.split(""); Figure { required property string modelData; text: modelData; size: 66; family: me.face("grotesk"); weight: me.it.face ? me.weight() : 500; color: me.ink } } }
            gaps: Repeater {
                model: letters.text.length
                Rectangle { required property int index; readonly property var l: each.itemAt(index); width: 7; height: 74; rotation: 45; antialiasing: true; x: (l?.x ?? 0) + (l?.width ?? 0) * [.24, .7, .34, .62][index % 4] - 4; y: 16 + 66 * [.7, .34, .28, .72][index % 4] - 37 }
            }
        }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter; spacing: 16
            Text { text: me.now.getDate() + " " + me.here.monthName(me.now.getMonth()).toLocaleUpperCase(me.here) + " " + me.now.getFullYear(); color: me.ink; renderType: Text.CurveRendering; font { family: me.face("grotesk"); variableAxes: me.axes("grotesk", Font.DemiBold); pixelSize: 23; weight: Font.DemiBold; letterSpacing: 3.4 } }
            Rectangle { width: 26; height: 3; radius: 1.5; color: me.tint; anchors.verticalCenter: parent.verticalCenter }
            Text { text: me.here.toString(me.now, me.form); color: me.ink; renderType: Text.CurveRendering; font { family: me.face("grotesk"); variableAxes: me.axes("grotesk", Font.DemiBold); pixelSize: 23; weight: Font.DemiBold; letterSpacing: 3.4; features: ({ "tnum": 1 }) } }
        }
    } }

    // ---- leaning digits, cut through by one long stroke
    Component { id: slice; Column {
        spacing: 24
        Cut {
            anchors.horizontalCenter: parent.horizontalCenter
            Row { leftPadding: 44; rightPadding: 44; topPadding: 12; bottomPadding: 12; Figure { text: me.hour + ":" + me.minute; steady: true; size: 138; family: me.face("grotesk"); weight: me.it.face ? me.weight() : 800; color: me.ink; transform: Matrix4x4 { matrix: Qt.matrix4x4(1, -.2, 0, 14, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) } } }
            gaps: Repeater { model: 5; Rectangle { required property int index; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: index % 2 ? 13 : -9; width: 9; height: 260; rotation: 50; antialiasing: true; x: parent.width * (.13 + index * .185) - 4 } }
        }
        Text { visible: me.size !== "s"; anchors.horizontalCenter: parent.horizontalCenter; text: (me.now.getDate() + "  " + me.here.monthName(me.now.getMonth()) + "  " + me.now.getFullYear()).toLocaleUpperCase(me.here); color: me.tint; renderType: Text.CurveRendering; font { family: me.face("tall"); variableAxes: me.axes("tall", Font.Medium); weight: Font.Medium; pixelSize: 36; letterSpacing: 7 } }
    } }

    // ---- square dials: marks along the edge, longer into the corners
    component Marks: Repeater {
        id: marks
        property real side: 320; property real inset: 16; property real thin: 3; property real minor: 11; property real extent: 11
        model: 60
        Rectangle {
            required property int index
            readonly property real a: index * Math.PI / 30
            readonly property bool major: index % 5 === 0
            readonly property real reach: (marks.side / 2 - marks.inset) / Math.max(Math.abs(Math.sin(a)), Math.abs(Math.cos(a)))
            readonly property real len: major ? marks.extent : marks.minor
            width: marks.thin * (major && marks.extent > marks.minor ? 1.5 : 1); height: len; radius: width / 2; antialiasing: true; color: major ? me.ink : Qt.alpha(me.ink, .45); rotation: index * 6
            x: marks.side / 2 + Math.sin(a) * (reach - len / 2) - width / 2; y: marks.side / 2 - Math.cos(a) * (reach - len / 2) - height / 2
        }
    }
    Component { id: square; Item {
        readonly property size wants: Qt.size(320, 320)
        width: 320 * me.k; height: width
        Item {
            width: 320; height: 320; scale: me.k; transformOrigin: Item.TopLeft
            Marks {}
            Column {
                anchors.centerIn: parent; spacing: 18
                Figure { anchors.horizontalCenter: parent.horizontalCenter; text: me.hour + ":" + me.minute; steady: true; size: 62; spacing: -.02; family: me.face("grotesk"); weight: me.weight("grotesk"); color: me.ink }
                Text { anchors.horizontalCenter: parent.horizontalCenter; text: me.here.dayName(me.now.getDay(), Locale.ShortFormat).replace(".", "") + " " + me.now.getDate(); color: me.tint; renderType: Text.CurveRendering; font { family: me.face("grotesk"); variableAxes: me.axes("grotesk", Font.DemiBold); pixelSize: 23; weight: Font.DemiBold } }
            }
        }
    } }
    Component { id: station; Item {
        id: st
        readonly property size wants: Qt.size(320, 320)
        readonly property real m: me.now.getMinutes()
        width: 320 * me.k; height: width
        Item {
            width: 320; height: 320; scale: me.k; transformOrigin: Item.TopLeft
            Marks { minor: 7; extent: 20; thin: 2.6 }
            Repeater { model: 4; Figure { required property int index; text: ["12", "3", "6", "9"][index]; size: 32; family: me.face("grotesk"); weight: me.weight("grotesk"); color: me.ink; x: 160 + [0, 94, 0, -94][index] - width / 2; y: 160 + [-94, 0, 94, 0][index] - height / 2 } }
            component Rod: Rectangle { property real turn; property real extent; property real tail: 0; height: extent + tail; radius: width / 2; antialiasing: true; x: 160 - width / 2; y: 160 - extent; transform: Rotation { origin { x: width / 2; y: extent } angle: turn } }
            Rod { turn: me.now.getHours() % 12 * 30 + st.m / 2; extent: 66; tail: 14; width: 11; color: me.ink }
            Rod { turn: st.m * 6; extent: 118; tail: 18; width: 7; color: me.tint }
            Rectangle { anchors.centerIn: parent; width: 17; height: 17; radius: 8.5; color: me.tint; Rectangle { anchors.centerIn: parent; width: 6; height: 6; radius: 3; color: me.back } }
        }
    } }
}
