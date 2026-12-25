import QtQuick
import QtQuick.Layouts
import "I18n.js" as T

Item {
    id: pg
    Component.onCompleted: Screens.look()
    // only scales that give whole pixels, as Hyprland wants them; for a step that does not fit the one next to it
    function scales(w, h, now) {
        const r = []
        for (const step of [[120], [150, 160], [180, 192], [210, 200], [240], [300], [360]]) { const n = step.find(x => w * 120 % x === 0 && h * 120 % x === 0 && w * 120 / x >= 1000 && h * 120 / x >= 600); if (n) r.push(n / 120) }
        if (now && !r.some(x => Math.abs(x - now) < .004)) r.push(now)
        return (r.length ? r : [1]).sort((a, b) => a - b)
    }
    function nearest(list, v) { return list.reduce((a, b) => Math.abs(b - v) < Math.abs(a - v) ? b : a) }
    function pct(v) { return Math.round(v * 100) + "%" }
    SetPage {
        anchors.fill: parent; bottomMargin: ask.visible ? 100 : 0
        SetCard { title: T.tr("Brightness"); visible: Screens.kind !== ""; SetSlide { name: T.tr("Brightness"); icon: "video-display-brightness"; value: Screens.level; onMoved: v => Screens.set(v) } }
        Repeater {
            model: SetHypr.s.screens.map(m => m.name)
            SetCard {
                id: card
                required property string modelData
                readonly property var m: SetHypr.s.screens.find(x => x.name === modelData) ?? { title: "", name: "", width: 1, height: 1, rate: 0, scale: 1, modes: [] }
                readonly property string size: m.width + "x" + m.height
                readonly property var sizes: { const r = [...new Set([size, ...m.modes.map(x => x.split("@")[0])])]; return r.sort((a, b) => { const p = a.split("x"), q = b.split("x"); return q[0] - p[0] || q[1] - p[1] }) }
                readonly property var rates: m.modes.filter(x => x.startsWith(size + "@")).sort((a, b) => b.split("@")[1] - a.split("@")[1])
                readonly property string mode: SetHypr.now(m)[0]
                // a new size takes its fastest rate, and the scale closest to the one before
                function pick(to) { const mode = m.modes.filter(x => x.startsWith(to + "@")).sort((a, b) => b.split("@")[1] - a.split("@")[1])[0]; if (mode) { const [w, h] = to.split("x").map(Number); SetHypr.tryScreen(modelData, mode, pg.nearest(pg.scales(w, h), m.scale)) } }
                title: m.title === m.name ? "" : m.title
                SetLine { text: m.name; sub: m.width + " × " + m.height + " · " + Math.round(m.rate) + " Hz · " + T.tr("scale") + " " + pg.pct(m.scale) }
                SetLine { visible: card.sizes.length > 1; text: T.tr("Resolution") }
                SetChoice { visible: card.sizes.length > 1; Layout.fillWidth: true; model: card.sizes.map(x => [x, x.replace("x", " × ")]); value: card.size; onPick: v => card.pick(v) }
                SetLine { visible: card.rates.length > 1; text: T.tr("Pictures per second"); SetChoice { Layout.maximumWidth: 420; model: card.rates.map(x => [x, Math.round(x.split("@")[1]) + " Hz"]); value: card.mode; onPick: v => SetHypr.tryScreen(card.modelData, v, card.m.scale) } }
                SetLine { text: T.tr("Size"); sub: T.tr("Text and windows"); visible: options.model.length > 1
                    SetChoice { id: options; model: pg.scales(card.m.width, card.m.height, card.m.scale).map(x => [x, pg.pct(x)]); value: model.find(x => Math.abs(x[0] - card.m.scale) < .004)?.[0]; onPick: v => SetHypr.tryScreen(card.modelData, card.mode, v) } }
            }
        }
    }
    Rectangle {      // stays in sight, and nothing moves under the pointer
        id: ask; visible: SetHypr.trial !== null
        x: 24; anchors { bottom: parent.bottom; bottomMargin: 18 } width: Math.min(parent.width - 48, 680); height: 70; radius: 18; color: Theme.base; border { width: 1; color: Theme.fill }
        SetLine {
            anchors { fill: parent; leftMargin: 18; rightMargin: 18 } text: T.tr("Keep this picture?"); sub: T.tr("Without an answer the screen goes back.")
            SetPill { text: T.tr("Go back") + " (" + SetHypr.left + ")"; onHit: SetHypr.undo() }
            SetPill { text: T.tr("Keep"); on: true; onHit: SetHypr.keep() }
        }
    }
}
