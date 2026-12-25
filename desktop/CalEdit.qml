import QtQuick
import "I18n.js" as T

// Everything about one entry. The month beside it stays in use: a click there sets the date whose pill is lit.
CalCard {
    id: card
    property var e: null              // the entry as it was, null: a new one
    property string id: ""
    property bool whole: true
    property bool todo: false
    property string startDay: "2026-01-01"
    property int startMin: 540
    property string endDay: "2026-01-01"
    property int endMin: 600
    property string kind: "none"
    property var days: []
    property string until: ""
    property var remind: null
    property string colour: ""
    property string lit: "start"      // start, end, until
    property bool sending: false
    property bool sure: false
    property bool trouble: false
    readonly property string date: lit === "end" ? endDay : lit === "until" && until ? until : startDay
    signal closed(string day)      // the day of a saved entry, else empty
    readonly property var here: Qt.locale()

    function open(entry, day, words) {
        e = entry; id = entry?.id ?? ""; sending = sure = trouble = false; lit = "start"
        title.text = entry?.title ?? words; note.text = entry?.text ?? ""
        whole = entry?.allday ?? true; todo = entry?.todo ?? false
        const now = Math.min(1380, (new Date().getHours() + 1) * 60)
        startDay = entry ? entry.base[0].slice(0, 10) : day; endDay = entry ? entry.base[1].slice(0, 10) : day
        startMin = entry && !whole ? Cal.minutes(entry.base[0]) : now; endMin = entry && !whole ? Cal.minutes(entry.base[1]) : now < 1380 ? now + 60 : 1439
        kind = entry?.repeat.kind ?? "none"; days = entry?.repeat.days ?? []; until = entry?.repeat.until ?? ""
        remind = entry ? entry.remind : null; colour = entry?.colour ?? ""
        flick.contentY = 0; title.input.forceActiveFocus(); title.input.cursorPosition = title.text.length
    }
    function focusTitle() { title.input.forceActiveFocus() }
    function span() { return Math.round((Cal.day(endDay) - Cal.day(startDay)) / 864e5) * 1440 + endMin - startMin }
    function setStart(d, m) {      // the length stays
        const long = Math.max(0, span()), t = m + (whole ? 0 : long)
        endDay = Cal.iso(Cal.shift(Cal.day(d), whole ? Math.round(long / 1440) : Math.floor(t / 1440))); if (!whole) endMin = t % 1440
        startDay = d; startMin = m; if (until && until < d) until = d
    }
    function setEnd(d, m) {
        endDay = d; endMin = m
        if (d < startDay) startDay = d
        if (!whole && span() < 0) { if (endMin === m && d === startDay) endDay = Cal.iso(Cal.shift(Cal.day(d), 1)) }      // 22.00 to 1.00 goes over midnight
    }
    function pick(d) { if (lit === "end") setEnd(d, endMin); else if (lit === "until") until = d < startDay ? startDay : d; else setStart(d, startMin) }
    function setWhole(v) { whole = v; if (!v && span() < 0) { endDay = startDay; endMin = Math.min(1439, startMin + 60) } if (typeof remind === "number") remind = v ? (remind >= 1440 ? 900 : -540) : remind < 0 ? 0 : remind === 900 ? 1440 : remind }
    function setDay(n) { const has = days.includes(n); days = has ? days.filter(x => x !== n) : [...days, n].sort() }
    function save() {
        from.settle(); if (till.visible) till.settle()
        if (!title.text.trim()) { trouble = true; title.input.forceActiveFocus(); return }
        if (sending) return
        sending = true
        const at = (d, m) => d + "T" + String(Math.floor(m / 60)).padStart(2, "0") + ":" + String(m % 60).padStart(2, "0")
        Cal.save({ id: id || null, title: title.text, text: note.text, allday: whole, todo: todo, start: at(startDay, startMin), end: todo ? at(startDay, startMin) : at(endDay, endMin), colour: colour, remind: remind,
            repeat: { kind: kind === "days" && !days.length ? "none" : kind, days: kind === "days" ? days : [], until: kind !== "none" && until ? until : null } })
    }
    Connections { target: Cal; enabled: card.sending; function onSaved() { card.sending = false; card.closed(card.startDay) } function onFailed() { card.sending = false; card.trouble = true } }
    Keys.onPressed: k => { if ((k.key === Qt.Key_Return || k.key === Qt.Key_Enter || k.key === Qt.Key_S) && k.modifiers & Qt.ControlModifier) { save(); k.accepted = true } }

    component Label: Text { color: Theme.dim; font.pixelSize: 11; height: 16; verticalAlignment: Text.AlignVCenter }
    component Pick: Flow {
        id: p
        property var model: []
        property var value
        signal chose(var v)
        width: parent.width; spacing: 6
        Repeater { model: p.model; CalChip { required property var modelData; choice: true; text: modelData[1]; on: p.value === modelData[0]; onHit: p.chose(modelData[0]) } }
    }
    component Line: Item {
        property alias text: words.text
        default property alias inside: right.data
        width: parent.width; height: 30
        Text { id: words; anchors.verticalCenter: parent.verticalCenter; color: Theme.ink; font.pixelSize: 13 }
        Row { id: right; anchors { right: parent.right; verticalCenter: parent.verticalCenter } spacing: 6 }
    }

    Text { x: 18; y: 10; height: 30; verticalAlignment: Text.AlignVCenter; text: card.id ? T.tr("Edit") : T.tr("New entry"); color: Theme.ink; font.pixelSize: 15; font.weight: Font.DemiBold }
    CalRound { anchors { right: parent.right; rightMargin: 12 } y: 10; icon: "window-close-symbolic"; tip: T.tr("Cancel"); onHit: card.closed("") }
    Flickable {
        id: flick; anchors { left: parent.left; right: parent.right; top: parent.top; topMargin: 48; bottom: foot.top; bottomMargin: 10 } contentHeight: col.height; clip: true; boundsBehavior: Flickable.StopAtBounds
        // the keyboard brings a hidden part into view
        readonly property Item at: card.Window.activeFocusItem
        onAtChanged: { for (let i = at; i; i = i.parent) if (i === col) { const y = at.mapToItem(col, 0, 0).y; if (y < contentY) contentY = Math.max(0, y - 8); else if (y + at.height > contentY + height) contentY = Math.min(contentHeight - height, y + at.height - height + 8); return } }
        Column {
            id: col; x: 14; width: parent.width - 28; spacing: 9
            SetField { id: title; width: parent.width; hint: T.tr("Title"); wrong: card.trouble && !text.trim(); input.maximumLength: 500; onAccepted: card.save() }
            Rectangle {
                width: parent.width; height: 54; radius: 14; color: Qt.alpha(Theme.ink, .08); border { width: note.activeFocus ? 1 : 0; color: Theme.fill }
                Flickable {
                    id: scroll; anchors { fill: parent; margins: 8; leftMargin: 16 } contentHeight: note.implicitHeight; clip: true; boundsBehavior: Flickable.StopAtBounds
                    TextEdit {
                        id: note; width: scroll.width; height: Math.max(implicitHeight, scroll.height); color: Theme.ink; selectionColor: Theme.fill; selectByMouse: true; font.pixelSize: 13; wrapMode: TextEdit.Wrap; textFormat: TextEdit.PlainText; activeFocusOnTab: true; Accessible.name: T.tr("Note"); Accessible.multiLine: true
                        KeyNavigation.priority: KeyNavigation.BeforeItem; KeyNavigation.tab: timed; KeyNavigation.backtab: title.input
                        onCursorRectangleChanged: { const r = cursorRectangle; if (r.y < scroll.contentY) scroll.contentY = r.y; else if (r.y + r.height > scroll.contentY + scroll.height) scroll.contentY = r.y + r.height - scroll.height }
                        Text { text: T.tr("Note"); color: Theme.dim; font.pixelSize: 13; visible: !note.text && !note.activeFocus }
                    }
                }
            }
            Column {
                width: parent.width; spacing: 4
                Row {
                    width: parent.width; spacing: 20
                    Line { width: (parent.width - 20) / 2; text: T.tr("All day"); SetSwitch { id: timed; name: T.tr("All day"); on: card.whole; onHit: card.setWhole(!card.whole) } }
                    Line { width: (parent.width - 20) / 2; text: T.tr("Task"); SetSwitch { name: T.tr("Task"); on: card.todo; onHit: { card.todo = !card.todo; if (card.lit === "end") card.lit = "start" } } }
                }
                Line { text: card.todo ? T.tr("Due") : T.tr("Starts"); CalWhen { id: from; name: card.todo ? T.tr("Due") : T.tr("Starts"); day: card.startDay; minutes: card.startMin; timed: !card.whole; lit: card.lit === "start"; onLightUp: card.lit = "start"; onMoved: (d, m) => card.setStart(d, m) } }
                Line { visible: !card.todo; text: T.tr("Ends"); CalWhen { id: till; name: T.tr("Ends"); day: card.endDay; minutes: card.endMin; timed: !card.whole; lit: card.lit === "end"; onLightUp: card.lit = "end"; onMoved: (d, m) => card.setEnd(d, m) } }
            }
            Column {
                width: parent.width; spacing: 5
                Label { text: T.tr("Repeat") }
                Pick { value: card.kind; onChose: v => { card.kind = v; if (v === "days" && !card.days.length) card.days = [(Cal.day(card.startDay).getDay() + 6) % 7]; if (v === "none" && card.lit === "until") card.lit = "start" }
                    model: [["none", T.tr("Never")], ["daily", T.tr("Daily")], ["weekly", T.tr("Weekly")], ["monthly", T.tr("Monthly")], ["yearly", T.tr("Yearly")], ["days", T.tr("Weekdays")], ...(card.e?.repeat.kind === "other" ? [["other", T.tr("As it is")]] : [])] }
                Row {
                    visible: card.kind === "days"; spacing: 8
                    Repeater {
                        model: 7
                        Rectangle {
                            id: wd
                            required property int index
                            readonly property int n: (card.here.firstDayOfWeek + 6 + index) % 7      // Monday is 0
                            readonly property bool on: card.days.includes(n)
                            width: 34; height: 30; radius: 10; color: on ? Theme.fill : Qt.alpha(Theme.ink, wa.containsMouse ? .2 : .12); border { width: activeFocus ? 2 : 0; color: Theme.ink }
                            Behavior on color { ColorAnimation { duration: 120 } }
                            activeFocusOnTab: visible; Accessible.role: Accessible.CheckBox; Accessible.focusable: true; Accessible.checkable: true; Accessible.checked: on; Accessible.name: card.here.dayName((n + 1) % 7); Accessible.onPressAction: card.setDay(n)
                            Keys.onSpacePressed: card.setDay(n); Keys.onReturnPressed: card.setDay(n)
                            Text { anchors.centerIn: parent; text: card.here.dayName((wd.n + 1) % 7, Locale.ShortFormat).slice(0, 2); color: wd.on ? Theme.dark : Theme.ink; font.pixelSize: 11; font.weight: Font.DemiBold }
                            MouseArea { id: wa; anchors.fill: parent; hoverEnabled: true; onClicked: card.setDay(wd.n) }
                        }
                    }
                }
                Line {
                    visible: card.kind !== "none" && card.kind !== "other"; text: T.tr("Until")
                    CalChip { choice: true; anchors.verticalCenter: parent.verticalCenter; text: T.tr("No end"); on: !card.until; onHit: { card.until = ""; if (card.lit === "until") card.lit = "start" } }
                    CalChip { visible: !card.until; anchors.verticalCenter: parent.verticalCenter; choice: true; text: T.tr("Choose a day"); onHit: { card.until = Cal.iso(Cal.shift(Cal.day(card.startDay), 28)); card.lit = "until"; ending.grab() } }
                    CalWhen { id: ending; visible: !!card.until; name: T.tr("Until"); timed: false; day: card.until || card.startDay; lit: card.lit === "until"; onLightUp: if (visible) card.lit = "until"; onMoved: (d, m) => card.until = d < card.startDay ? card.startDay : d }
                }
            }
            Column {
                width: parent.width; spacing: 5
                Label { text: T.tr("Reminder") }
                Pick { value: card.remind; onChose: v => card.remind = v
                    model: [[null, T.tr("None")], ...(card.whole ? [[-540, T.tr("Same day") + ", " + Cal.clock(540)], [900, T.tr("Day before") + ", " + Cal.clock(540)]] : [[0, T.tr("At the time")], [5, "5 min"], [15, "15 min"], [30, "30 min"], [60, T.tr("1 hour")], [1440, T.tr("1 day")]]), ...(card.e && ![null, -540, 900, 0, 5, 15, 30, 60, 1440].includes(card.e.remind) ? [[card.e.remind, T.tr("As it is")]] : [])] }
            }
            Column {
                width: parent.width; topPadding: 2
                Row {
                    spacing: 13; Accessible.role: Accessible.Grouping; Accessible.name: T.tr("Colour")
                    Repeater {
                        model: Cal.names
                        Rectangle {
                            id: dot
                            required property var modelData
                            readonly property bool on: card.colour === modelData[0]
                            width: 28; height: 28; radius: 14; color: "transparent"; border { width: on || activeFocus ? 2 : 0; color: activeFocus ? Theme.ink : Cal.shade(modelData[0]) }
                            activeFocusOnTab: true; Accessible.role: Accessible.RadioButton; Accessible.focusable: true; Accessible.checkable: true; Accessible.checked: on; Accessible.name: T.tr(modelData[1]); Accessible.onPressAction: card.colour = modelData[0]
                            Keys.onSpacePressed: card.colour = modelData[0]; Keys.onReturnPressed: card.colour = modelData[0]
                            Rectangle { anchors.centerIn: parent; width: dot.on ? 18 : 22; height: width; radius: width / 2; color: Cal.shade(dot.modelData[0]); scale: ca.containsMouse && !dot.on ? 1.1 : 1; Behavior on scale { NumberAnimation { duration: 90 } } Behavior on width { NumberAnimation { duration: 120 } } }
                            MouseArea { id: ca; anchors.fill: parent; hoverEnabled: true; onClicked: card.colour = dot.modelData[0] }
                        }
                    }
                }
            }
            Text { visible: !!card.e?.series; width: parent.width; text: T.tr("Changes apply to every day it repeats."); color: Theme.dim; font.pixelSize: 11; wrapMode: Text.Wrap }
            Item { width: 1; height: 1 }
        }
    }
    Rectangle { anchors { left: parent.left; right: parent.right; bottom: foot.top; bottomMargin: 9 } height: 1; color: Theme.line; visible: flick.contentHeight > flick.height }
    Item {
        id: foot; anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 12 } height: 32
        SetPill { visible: !!card.id; text: T.tr("Remove"); onHit: { Cal.remove(card.e, false); card.closed("") } }
        Text { anchors { left: parent.left; leftMargin: 6; verticalCenter: parent.verticalCenter } visible: card.trouble && !!title.text.trim() && !card.id; text: T.tr("Could not be saved"); color: "#ff8a7a"; font.pixelSize: 12 }
        SetPill { anchors.right: parent.right; text: T.tr("Save"); on: true; onHit: card.save() }
    }
}
