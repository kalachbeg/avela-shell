import QtQuick
import "I18n.js" as T

// Up to eight programs to start from the desktop. They are chosen in a list.
Widget {
    id: me
    readonly property int most: ({ s: 4, m: look === "icons" ? 4 : 5, l: 8 })[size]
    readonly property var mine: (it.apps ?? []).map(id => Search.all.find(a => a.id === id)).filter(a => a)
    readonly property var shown: (sample && !mine.length ? example : mine).slice(0, most)
    readonly property var example: { const known = ["org.kde.dolphin", "firefox", "org.kde.konsole", "org.kde.kate", "org.kde.gwenview", "org.kde.okular", "org.kde.discover", "avela-settings"], l = known.map(id => Search.all.find(a => a.id === id)).filter(a => a); return [...l, ...Search.all.filter(a => !l.includes(a))] }
    readonly property bool named: look !== "icons"
    words: shown.length ? shown.map(a => a.name).join(", ") : T.tr("Choose programs")
    more: [{ text: T.tr("Choose programs") + " …", icon: "list-add-symbolic", run: () => choose() }]
    function choose() { if (!sample) Desk.show("pick", { title: T.tr("Choose programs"), most: 8, chosen: it.apps ?? [], point: mapToItem(null, width / 2, height / 2), all: () => Search.all.map(a => ({ id: a.id, text: a.name, sub: a.genericName ?? "", icon: a.icon })), name: id => Search.all.find(a => a.id === id)?.name ?? id, done: l => change({ apps: l }) }, screen) }
    property var under: null      // what the pointer is on; the click itself belongs to the frame, so that a widget can be moved by its pictures too
    function hit() { if (!shown.length) choose(); else if (under) under.go(); else if (!sample) Start.app(shown[0]) }
    WidgetAsk { visible: !me.shown.length; of: me; icon: "applications-all"; text: T.tr("Choose programs") }
    Grid {
        id: grid; anchors { fill: parent; margins: me.size === "s" ? 12 : 9 }
        columns: me.size === "s" ? 2 : me.look === "names" && me.size === "l" ? 4 : Math.max(me.size === "l" ? 8 : me.most - 1, me.shown.length)
        readonly property int rows2: me.size === "s" || me.look === "names" && me.size === "l" ? 2 : 1
        readonly property real one: width / columns
        readonly property real tall: height / rows2
        readonly property real pic: Math.min(72, Math.round(Math.min(one - 18, me.named ? tall - 34 : tall - 14)))
        Repeater {
            model: me.shown
            Item {
                id: app
                required property var modelData
                width: grid.one; height: grid.tall
                Accessible.role: Accessible.Button; Accessible.name: modelData.name; Accessible.onPressAction: go()
                function go() { if (!me.sample) { jump.restart(); Start.app(modelData) } }
                Rectangle { anchors { fill: parent; margins: 2 } radius: Theme.radius; color: Qt.alpha(me.ink, over.hovered ? .1 : 0); Behavior on color { Tint {} } }
                Icon { id: pic; anchors.horizontalCenter: parent.horizontalCenter; y: me.named ? (parent.height - grid.pic - 21) / 2 : (parent.height - grid.pic) / 2; implicitSize: grid.pic; name: app.modelData.icon; 
                    SequentialAnimation { id: jump; NumberAnimation { target: pic; property: "opacity"; to: .5; duration: Theme.quick } NumberAnimation { target: pic; property: "opacity"; to: 1; duration: Theme.settle } } }
                Text { visible: me.named; anchors { horizontalCenter: parent.horizontalCenter; top: pic.bottom; topMargin: 5 } width: Math.min(implicitWidth, parent.width - 8); text: app.modelData.name; color: me.ink; font.family: me.face("plain"); font.variableAxes: me.axes("plain", Font.Medium); font.pixelSize: 12; font.weight: Font.Medium; elide: Text.ElideRight; textFormat: Text.PlainText }
                HoverHandler { id: over; enabled: !me.sample; cursorShape: Qt.PointingHandCursor; onHoveredChanged: if (hovered) me.under = app; else if (me.under === app) me.under = null }
            }
        }
    }
}
