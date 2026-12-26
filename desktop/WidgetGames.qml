import QtQuick
import QtQuick.Effects
import "I18n.js" as T

// The games that were played last, from what Steam and Lutris keep on this computer. A click starts one.
Widget {
    id: me
    readonly property int most: look === "shelf" ? ({ s: 1, m: 3, l: 5 })[size] : look === "last" ? 1 : ({ s: 2, m: 3, l: 5 })[size]
    readonly property var list: (sample ? [{ name: T.tr("A long journey"), minutes: 2530, last: 1 }, { name: T.tr("Small islands"), minutes: 610, last: 1 }, { name: T.tr("Night train"), minutes: 95, last: 1 }, { name: T.tr("The lighthouse"), minutes: 0, last: 1 }] : read.got ?? []).slice(0, most)
    function hours(g) { return !g.minutes ? T.tr("Not played yet") : g.minutes < 60 ? g.minutes + " " + T.tr("min") : (g.minutes < 600 ? Qt.locale().toString(g.minutes / 60, "f", 1) : Math.round(g.minutes / 60)) + " " + T.tr("h") }
    function when(g) { return g.last > 1e6 ? Cal.near(Cal.iso(new Date(g.last * 1000))) : "" }
    uses: true
    words: list.length ? T.tr("Games") + ": " + list.map(g => g.name).join(", ") : T.tr("Choose where your games are")
    // nothing is read before it was said where from
    readonly property var from: it.from ?? []
    Reads { id: read; seen: me.seen && !me.sample; every: 240; command: me.from.length ? ["games.py", ...me.from] : [] }
    more: [{ text: T.tr("Where the games are") + " …", icon: "folder-symbolic", run: () => choose() }, ...parts.entries]
    WidgetParts { id: parts; of: me; all: [["time", T.tr("Time played")], ["day", T.tr("Played last")]] }
    function choose() { if (!sample) Desk.show("pick", { title: T.tr("Where the games are"), most: 2, chosen: from, point: mapToItem(null, width / 2, height / 2), all: () => [{ id: "steam", text: "Steam", sub: T.tr("Read from its files on this computer"), icon: "steam" }, { id: "lutris", text: "Lutris", sub: T.tr("Read from its files on this computer"), icon: "lutris" }], name: id => id, done: l => change({ from: l }) }, screen) }
    function note(g, day) { return [parts.has("time") ? hours(g) : "", day && parts.has("day") ? when(g) : ""].filter(t => t).join("  ·  ") }
    function play(g) { if (!sample && g?.run) { Start.go(g.run); later.restart() } }
    Timer { id: later; interval: 120000; onTriggered: read.again() }      // now it was played last
    property var under: null      // the game the pointer is on
    function hit() { if (!list.length) choose(); else play(under ?? list[0]) }
    WidgetAsk { visible: !me.list.length; of: me; icon: "applications-games"; text: T.tr(!me.from.length ? "Choose where your games are" : read.got ? "No games found here" : "One moment") }

    // the cover, or the name on a coloured ground when there is none
    component Cover: Item {
        id: cover
        property var game
        property real round: 12
        readonly property bool good: art.status === Image.Ready
        Rectangle { anchors.fill: parent; radius: cover.round; visible: !cover.good; gradient: Gradient { GradientStop { position: 0; color: Theme.material.mix(me.tint, me.back, .85) } GradientStop { position: 1; color: Theme.material.mix(me.tint, me.back, .45) } }
            Text { anchors { fill: parent; margins: Math.min(12, parent.width * .1) } text: cover.game?.name ?? ""; color: Theme.textOn(Theme.material.mix(me.tint, me.back, .65)); font.family: me.face("tall"); font.variableAxes: me.axes("tall", me.weight("tall")); font.weight: me.weight("tall"); font.pixelSize: Math.max(9, cover.width * .22); fontSizeMode: Text.Fit; minimumPixelSize: 7; lineHeight: .9; wrapMode: Text.WordWrap; elide: Text.ElideRight; verticalAlignment: Text.AlignBottom; fontSizeMode: Text.Fit; minimumPixelSize: 7; textFormat: Text.PlainText } }
        Image { id: art; anchors.fill: parent; visible: false; source: cover.game?.picture ? "file://" + cover.game.picture.split("/").map(encodeURIComponent).join("/") : ""; sourceSize { width: Math.ceil(cover.width * Screen.devicePixelRatio) } fillMode: Image.PreserveAspectCrop; asynchronous: true; layer.enabled: true }
        Rectangle { id: shape; anchors.fill: parent; radius: cover.round; visible: false; layer.enabled: true }
        MultiEffect { anchors.fill: parent; visible: cover.good; source: art; maskEnabled: true; maskSource: shape; maskThresholdMin: .5; maskSpreadAtMin: 1 }
        Rectangle { anchors.fill: parent; radius: cover.round; color: "transparent"; border { width: 1; color: Qt.alpha(me.ink, .14) } }
    }
    Loader { anchors.fill: parent; sourceComponent: !me.list.length ? null : ({ shelf: shelf, list: rows, last: last })[me.look] ?? shelf }

    // covers next to each other
    Component { id: shelf; Item {
        id: board
        readonly property bool small: me.size === "s"
        readonly property real gap: 10
        readonly property real one: small ? (height - 24) * 2 / 3 : Math.min((height - 66) / 1.35, (width - 28 - gap * (me.list.length - 1)) / me.list.length)
        readonly property real tall: Math.min(one * 1.5, height - 28 - (small ? -4 : 38))
        Row { x: (parent.width - width) / 2; y: board.small ? 12 : 14; spacing: board.gap
            Repeater { model: me.list; Item { id: one; required property var modelData; width: board.one; height: board.tall + 38
                Accessible.role: Accessible.Button; Accessible.name: modelData.name; Accessible.onPressAction: me.play(modelData)
                Cover { id: art; width: parent.width; height: board.tall; game: one.modelData; scale: over.hovered ? 1.03 : 1; Behavior on scale { Glide { duration: Theme.quick } } }
                Text { visible: !board.small; y: board.tall + 7; width: parent.width; text: one.modelData.name; color: me.ink; font.pixelSize: 13; font.weight: Font.DemiBold; elide: Text.ElideRight; textFormat: Text.PlainText }
                Text { visible: !board.small; y: board.tall + 23; width: parent.width; text: me.note(one.modelData, false); color: me.dim; font.pixelSize: 12; elide: Text.ElideRight }
                HoverHandler { id: over; enabled: !me.sample; cursorShape: Qt.PointingHandCursor; onHoveredChanged: if (hovered) me.under = one.modelData; else if (me.under === one.modelData) me.under = null }
                } } }
    } }
    Component { id: rows; Column {
        id: col; anchors { fill: parent; margins: 8 }
        Repeater { model: me.list; Item { id: one; required property var modelData; width: col.width; height: col.height / me.most
            Accessible.role: Accessible.Button; Accessible.name: modelData.name; Accessible.onPressAction: me.play(modelData)
            Rectangle { anchors { fill: parent; margins: 1 } radius: Theme.radius; color: Qt.alpha(me.ink, over.hovered ? .1 : 0) }
            Cover { id: art; x: 8; anchors.verticalCenter: parent.verticalCenter; height: Math.min(parent.height - 12, 84); width: height * 2 / 3; round: 7; game: one.modelData }
            Column { x: art.x + art.width + 13; width: parent.width - x - 10; anchors.verticalCenter: parent.verticalCenter; spacing: 1
                Text { width: parent.width; text: one.modelData.name; color: me.ink; font.family: me.face("grotesk"); font.variableAxes: me.axes("grotesk", Font.Bold); font.pixelSize: 16; font.weight: Font.Bold; elide: Text.ElideRight; textFormat: Text.PlainText }
                Text { width: parent.width; text: me.note(one.modelData, me.size !== "s"); color: me.dim; font.pixelSize: 13; elide: Text.ElideRight } }
            HoverHandler { id: over; enabled: !me.sample; cursorShape: Qt.PointingHandCursor; onHoveredChanged: if (hovered) me.under = one.modelData; else if (me.under === one.modelData) me.under = null }
        } }
    } }
    // the last one large
    Component { id: last; Item {
        readonly property var game: me.list[0]
        Cover { id: art; x: 14; y: 14; height: parent.height - 28; width: height * 2 / 3; game: parent.game }
        Column { x: art.x + art.width + 18; width: parent.width - x - 16; y: 22; spacing: 3
            Text { width: parent.width; text: T.tr("Played last"); color: me.tint; font.family: me.face("grotesk"); font.variableAxes: me.axes("grotesk", Font.Bold); font.pixelSize: 14; font.weight: Font.Bold; elide: Text.ElideRight }
            Text { width: parent.width; text: art.game.name; color: me.ink; font.family: me.face("grotesk"); font.variableAxes: me.axes("grotesk", Font.ExtraBold); font.pixelSize: 24; font.weight: Font.ExtraBold; lineHeight: .95; wrapMode: Text.Wrap; maximumLineCount: 3; elide: Text.ElideRight; textFormat: Text.PlainText }
            Text { width: parent.width; text: me.note(art.game, true); color: me.dim; font.pixelSize: 13; elide: Text.ElideRight } }
        Rectangle { x: art.x + art.width + 18; anchors { bottom: art.bottom; bottomMargin: 4 } width: go.implicitWidth + 36; height: 36; radius: 18; color: me.tint; Text { id: go; anchors.centerIn: parent; text: "▶  " + T.tr("Start"); color: Theme.textOn(me.tint); font.pixelSize: 14; font.weight: Font.Bold } }
    } }
}
