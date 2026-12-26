import QtQuick
import QtQuick.Layouts
import Quickshell.Widgets
import Quickshell
import "I18n.js" as T

Item {
    id: pg
    property alias head: page.head
    readonly property real wide: page.wide
    signal follow(string page, string text)      // leads to another page
    function show(item, soft) { page.show(item, soft) }
    Component.onCompleted: Screens.look()
    // only scales that give whole pixels, so that nothing is blurred; for a step that does not fit the one next to it
    function scales(w, h, now) {
        const r = []
        for (const step of [[120], [150, 160], [180, 192], [210, 200], [240], [300], [360]]) { const n = step.find(x => w * 120 % x === 0 && h * 120 % x === 0 && w * 120 / x >= 1000 && h * 120 / x >= 600); if (n) r.push(n / 120) }
        if (now && !r.some(x => Math.abs(x - now) < .004)) r.push(now)
        return (r.length ? r : [1]).sort((a, b) => a - b)
    }
    function nearest(list, v) { return list.reduce((a, b) => Math.abs(b - v) < Math.abs(a - v) ? b : a) }
    function pct(v) { return Math.round(v * 100) + "%" }
    SetPage {
        id: page; anchors.fill: parent; bottomMargin: ask.visible ? 100 : 0
        Rectangle {      // the screens side by side, as large as things on them are
            id: table; visible: SetKde.s.screens.length > 0; Layout.fillWidth: true; implicitHeight: 196; radius: 18; border { width: 1; color: Qt.alpha(Theme.accent, .2) }
            gradient: Gradient { GradientStop { position: 0; color: Qt.alpha(Theme.ink, .04) } GradientStop { position: 1; color: Qt.alpha(Theme.accent, .2) } }
            readonly property var sizes: SetKde.s.screens.map(m => [m.width / m.scale, m.height / m.scale])
            readonly property real k: Math.min((width - 60 - 16 * sizes.length) / sizes.reduce((a, s) => a + s[0], 0), 136 / Math.max(...sizes.map(s => s[1])))
            Row {
                anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 18 } spacing: 16
                Repeater {
                    model: table.sizes.length
                    Item {
                        id: unit; required property int index
                        readonly property var size: table.sizes[index] ?? [16, 9]
                        anchors.bottom: parent.bottom; width: size[0] * table.k; height: size[1] * table.k + 18
                        Behavior on width { Glide {} }
                        Rectangle { anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom } width: 54; height: 5; radius: 2.5; color: Qt.alpha(Theme.ink, .4) }
                        Rectangle { anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 4 } width: 16; height: 15; color: Qt.alpha(Theme.ink, .28) }
                        Rectangle { width: parent.width; height: parent.height - 18; radius: 10; color: Theme.deep(Theme.base, 1.4); border { width: 1; color: Qt.alpha(Theme.ink, .3) }
                            ClippingRectangle { anchors { fill: parent; margins: 4 } radius: 7; color: "transparent"; SetDesk { width: Math.max(parent.width, parent.height * 16 / 9); anchors.centerIn: parent }
                                Rectangle { anchors.centerIn: parent; width: tag.implicitWidth + 24; height: 28; radius: 14; color: Qt.alpha(Theme.base, .88); Text { id: tag; anchors.centerIn: parent; text: SetKde.s.screens[unit.index]?.name ?? ""; color: Theme.ink; font.pixelSize: 12; font.weight: Font.DemiBold; textFormat: Text.PlainText } } } }
                    }
                }
            }
        }
        SetCard { icon: "video-display-brightness"; title: T.tr("Brightness"); visible: Screens.kind !== ""; SetSlide { name: T.tr("Brightness"); icon: "video-display-brightness"; value: Screens.level; onMoved: v => Screens.set(v) } }
        Repeater {
            model: SetKde.s.screens.map(m => m.name)
            SetCard {
                id: card
                required property string modelData
                readonly property var m: SetKde.s.screens.find(x => x.name === modelData) ?? { name: "", width: 1, height: 1, rate: 0, scale: 1, modes: [] }
                readonly property string size: m.width + "x" + m.height
                readonly property var sizes: { const r = [...new Set([size, ...m.modes.map(x => x.split("@")[0])])]; return r.sort((a, b) => { const p = a.split("x"), q = b.split("x"); return q[0] - p[0] || q[1] - p[1] }) }
                readonly property var rates: m.modes.filter(x => x.startsWith(size + "@")).sort((a, b) => b.split("@")[1] - a.split("@")[1])
                readonly property string mode: SetKde.now(m)[0]
                // a new size takes its fastest rate, and the scale closest to the one before
                function pick(to) { const mode = m.modes.filter(x => x.startsWith(to + "@")).sort((a, b) => b.split("@")[1] - a.split("@")[1])[0]; if (mode) { const [w, h] = to.split("x").map(Number); SetKde.tryScreen(modelData, mode, pg.nearest(pg.scales(w, h), m.scale)) } }
                icon: "video-display"; title: SetKde.title(m.name); sub: m.width + " × " + m.height + " · " + Math.round(m.rate) + " Hz · " + T.tr("scale") + " " + pg.pct(m.scale) + (title !== m.name ? " · " + m.name : "")
                SetLine { visible: card.sizes.length > 1; text: T.tr("Resolution") }
                SetChoice { visible: card.sizes.length > 1; Layout.fillWidth: true; model: card.sizes.map(x => [x, x.replace("x", " × ")]); value: card.size; onPick: v => card.pick(v) }
                SetLine { visible: card.rates.length > 1; text: T.tr("Pictures per second"); SetChoice { Layout.maximumWidth: 420; model: card.rates.map(x => [x, Math.round(x.split("@")[1]) + " Hz"]); value: card.mode; onPick: v => SetKde.tryScreen(card.modelData, v, card.m.scale) } }
                SetLine { text: T.tr("Size"); sub: T.tr("Text and windows"); visible: options.model.length > 1
                    SetChoice { id: options; model: pg.scales(card.m.width, card.m.height, card.m.scale).map(x => [x, pg.pct(x)]); value: model.find(x => Math.abs(x[0] - card.m.scale) < .004)?.[0]; onPick: v => SetKde.tryScreen(card.modelData, card.mode, v) } }
            }
        }
        SetCard { SetLine { icon: "video-display"; text: T.tr("Several screens"); sub: T.tr("Arrange them, turn or mirror one, choose the main one, or switch one on again"); SetPill { text: T.tr("Open KDE's page"); onHit: Quickshell.execDetached(["kcmshell6", "kcm_kscreen"]) } } }
        SetRow { link: true; icon: "redshift-status-on"; text: T.tr("Night light"); sub: T.tr("Easier on the eyes in the evening"); note: T.tr("Desktop"); onHit: pg.follow("desktop", T.tr("Night light")) }
    }
    Rectangle {      // stays in sight, and nothing moves under the pointer
        id: ask; visible: SetKde.trial !== null
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 18 } width: page.wide; height: 70; radius: 18; color: Theme.base; border { width: 1; color: Theme.fill }
        SetLine {
            anchors { left: parent.left; right: parent.right; leftMargin: 18; rightMargin: 18; verticalCenter: parent.verticalCenter } text: T.tr("Keep this picture?"); sub: T.tr("Without an answer the screen goes back.")
            SetPill { text: T.tr("Go back") + " (" + SetKde.left + ")"; onHit: SetKde.undo() }
            SetPill { text: T.tr("Keep"); on: true; onHit: SetKde.keep() }
        }
    }
}
