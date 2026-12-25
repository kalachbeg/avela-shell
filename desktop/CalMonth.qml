import QtQuick
import "I18n.js" as T

// The month: week numbers, today, the chosen day, and dots for the days with entries.
CalCard {
    id: card
    property string today
    property string chosen: today
    property date month: { const d = new Date(); return new Date(d.getFullYear(), d.getMonth(), 1) }      // the first day of the month on show
    property int went: 1
    signal picked(string day)
    signal typed(string letter)
    readonly property var here: Qt.locale()
    readonly property int first: here.firstDayOfWeek % 7
    readonly property date start: Cal.shift(month, -((month.getDay() - first + 7) % 7))
    implicitHeight: grid.y + grid.height + 12
    onStartChanged: Cal.show(start, Cal.shift(start, 41))

    function turn(n) { went = n > 0 ? 1 : -1; month = new Date(month.getFullYear(), month.getMonth() + n, 1); slide.restart() }
    function go(day) {      // choose a day, and the month it is in
        const d = Cal.day(day), n = (d.getFullYear() - month.getFullYear()) * 12 + d.getMonth() - month.getMonth()
        if (n) turn(n)
        chosen = day
    }
    function pick(day) { go(day); picked(day) }
    // weeks that start on Monday count as in ISO 8601, others from the week with 1 January
    function week(a) { const d = Cal.shift(a, first === 1 ? 3 : 6); return Math.ceil((Math.round((Date.UTC(d.getFullYear(), d.getMonth(), d.getDate()) - Date.UTC(d.getFullYear(), 0, 1)) / 864e5) + 1) / 7) }

    activeFocusOnTab: true
    Accessible.role: Accessible.Table; Accessible.name: title.text + ", " + here.toString(Cal.day(chosen || today), Locale.LongFormat); Accessible.focusable: true
    Keys.onPressed: e => {
        const by = { [Qt.Key_Left]: -1, [Qt.Key_Right]: 1, [Qt.Key_Up]: -7, [Qt.Key_Down]: 7 }[e.key]
        if (by && !(e.modifiers & ~Qt.KeypadModifier)) pick(Cal.iso(Cal.shift(Cal.day(chosen), by)))
        else if (e.key === Qt.Key_Home) pick(today)
        else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) typed("")
        else if (e.text.trim() && e.text >= " " && e.text !== "\x7f" && !(e.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier))) typed(e.text)
        else return
        e.accepted = true
    }
    Text {
        id: title; x: 18; y: 10; height: 30; verticalAlignment: Text.AlignVCenter; text: Cal.big(card.here.standaloneMonthName(card.month.getMonth())) + " " + card.month.getFullYear(); color: Theme.ink; font.pixelSize: 15; font.weight: Font.DemiBold
    }
    Row {
        anchors { right: parent.right; rightMargin: 12 } y: 10; spacing: 4
        CalChip { anchors.verticalCenter: parent.verticalCenter; visible: Cal.iso(card.month).slice(0, 7) !== card.today.slice(0, 7); text: T.tr("Today"); onHit: card.pick(card.today) }
        CalRound { icon: "go-previous-symbolic"; tip: T.tr("Previous"); onHit: card.turn(-1) }
        CalRound { icon: "go-next-symbolic"; tip: T.tr("Next"); onHit: card.turn(1) }
    }
    WheelHandler { property int sum: 0; onWheel: e => { sum += e.angleDelta.y; if (Math.abs(sum) >= 120) { card.turn(sum > 0 ? -1 : 1); sum = 0 } } }
    Item {
        id: grid; x: 10; y: 46; width: 324; height: 24 + 6 * 34; clip: true
        readonly property int cell: 42
        Repeater { model: 7; Text { required property int index; x: 28 + index * grid.cell; width: grid.cell; height: 24; text: card.here.dayName((card.first + index) % 7, Locale.ShortFormat).slice(0, 3); color: Theme.soft; font.pixelSize: 11; font.weight: Font.DemiBold; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter } }
        Rectangle { x: 27; y: 30; width: 1; height: 6 * 34 - 12; color: Theme.line }
        Item {
            id: sheet; y: 24; width: parent.width; height: 6 * 34
            ParallelAnimation {
                id: slide
                NumberAnimation { target: sheet; property: "y"; from: 24 + 14 * card.went; to: 24; duration: 180; easing.type: Easing.OutCubic }
                NumberAnimation { target: sheet; property: "opacity"; from: 0; to: 1; duration: 180 }
            }
            Repeater { model: 6; Text { required property int index; y: index * 34; width: 24; height: 34; text: card.week(Cal.shift(card.start, index * 7)); color: Theme.soft; opacity: .7; font.pixelSize: 10; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; Accessible.ignored: true } }
            Repeater {
                model: 42
                MouseArea {
                    id: day
                    required property int index
                    readonly property date date: Cal.shift(card.start, index)
                    readonly property string iso: Cal.iso(date)
                    readonly property bool now: iso === card.today
                    readonly property bool on: iso === card.chosen
                    readonly property var has: Cal.days[iso] ?? []
                    readonly property bool inside: date.getMonth() === card.month.getMonth()
                    x: 28 + index % 7 * grid.cell; y: Math.floor(index / 7) * 34; width: grid.cell; height: 34; hoverEnabled: true
                    onClicked: { card.forceActiveFocus(); card.pick(iso) }
                    Accessible.role: Accessible.Cell; Accessible.name: card.here.toString(date, Locale.LongFormat) + (has.length ? ", " + has.map(e => e.title).join(", ") : ""); Accessible.selected: on; Accessible.onPressAction: card.pick(iso)
                    Rectangle {
                        anchors.centerIn: parent; width: 32; height: 32; radius: 16
                        color: day.now ? Theme.fill : day.containsMouse || day.on ? Qt.alpha(Theme.ink, day.on ? .14 : .08) : "transparent"
                        border { width: day.on ? 2 : 0; color: day.now ? Theme.ink : Theme.accent }
                        Behavior on color { ColorAnimation { duration: 110 } }
                    }
                    Text { anchors.horizontalCenter: parent.horizontalCenter; y: day.has.length ? 6 : 9; text: day.date.getDate(); color: day.now ? Theme.dark : Theme.ink; opacity: day.now || day.inside ? 1 : .35; font.pixelSize: 13; font.weight: day.now || day.on ? Font.DemiBold : Font.Normal; font.features: { "tnum": 1 }
                        Behavior on y { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } } }
                    Row {      // at most three dots, each colour once
                        anchors.horizontalCenter: parent.horizontalCenter; y: 24; spacing: 2; opacity: day.inside ? 1 : .45
                        Repeater { model: [...new Set(day.has.map(e => Cal.shade(e.colour).toString()))].slice(0, 3); Rectangle { required property string modelData; width: 4; height: 4; radius: 2; color: day.now ? Theme.dark : modelData } }
                    }
                }
            }
        }
    }
}
