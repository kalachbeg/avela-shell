import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import "I18n.js" as T

SetPage {
    id: keys
    property var layouts: []
    property bool all: false      // the list of layouts is open
    function fold(t) { return t.toLowerCase().replace(/\u0307/g, "").replace(/ı/g, "i") }      // Turkish i
    Process { running: true; command: ["python3", "-I", SetKde.helper, "layouts"]; stdout: StdioCollector { onStreamFinished: { try { keys.layouts = JSON.parse(text) } catch (e) { console.warn("layouts:", e) } } } }
    SetCard { icon: "input-mouse"; title: T.tr("Mouse")
        SetLine { text: T.tr("Speed") }
        SetSlide { name: T.tr("Speed"); icon: "input-mouse-symbolic"; value: (SetKde.s.speed + 1) / 2; onMoved: v => SetKde.set("speed", Math.round((v * 2 - 1) * 100) / 100) }
        RowLayout { Layout.fillWidth: true; Layout.topMargin: -8; Text { text: T.tr("Slow"); color: Theme.dim; font.pixelSize: 11 } Item { Layout.fillWidth: true } Text { text: T.tr("Quick"); color: Theme.dim; font.pixelSize: 11 } }
        SetLine { text: T.tr("Acceleration"); sub: T.tr("Turn off for even movement in games"); SetSwitch { name: T.tr("Acceleration"); on: SetKde.s.accel; onHit: SetKde.set("accel", !on) } }
        SetLine { text: T.tr("Natural scrolling"); sub: T.tr("Content follows the finger, as on a phone"); SetSwitch { name: T.tr("Natural scrolling"); on: SetKde.s.natural; onHit: SetKde.set("natural", !on) } } }
    SetPointer {}
    SetCard { icon: "preferences-desktop-touchpad"; title: T.tr("Touchpad"); visible: SetKde.s.touchpad
        SetLine { text: T.tr("Natural scrolling"); sub: T.tr("Content follows the finger, as on a phone"); SetSwitch { name: T.tr("Touchpad") + ", " + T.tr("Natural scrolling"); on: SetKde.s.touchnatural; onHit: SetKde.set("touchnatural", !on) } } }
    SetCard { id: board; icon: "input-keyboard"; title: T.tr("Keyboard")
        SetLine { text: T.tr("Language"); sub: keys.layouts.find(l => l[0] === SetKde.s.layout)?.[1] ?? SetKde.s.layout.toUpperCase().split(",").join(", "); SetPill { text: T.tr("Change"); on: keys.all; onHit: { keys.all = !keys.all; if (keys.all) { find.text = ""; find.input.forceActiveFocus(); Qt.callLater(() => { keys.show(board, true); list.positionViewAtIndex(list.model.findIndex(l => l[0] === SetKde.s.layout), ListView.Center) }) } } } }
        SetField { id: find; visible: keys.all; Layout.fillWidth: true; icon: "search-symbolic"; hint: T.tr("Search"); input.Keys.onEscapePressed: keys.all = false; onAccepted: if (text && list.count) SetKde.set("layout", list.model[0][0]) }
        ListView {      // without a search only the main ones, not every variant
            id: list; visible: keys.all; Layout.fillWidth: true; implicitHeight: find.text ? Math.min(230, contentHeight) : 230; clip: true; spacing: 4; boundsBehavior: Flickable.StopAtBounds
            model: { const t = keys.fold(find.text.trim()); const rank = l => l[0] === t ? 0 : keys.fold(l[1]).startsWith(t) ? l[0].includes("(") ? 2 : 1 : 3
                return t ? keys.layouts.filter(l => keys.fold(l[1] + " " + l[0]).includes(t)).sort((a, b) => rank(a) - rank(b) || a[1].localeCompare(b[1])) : keys.layouts.filter(l => !l[0].includes("(") || l[0] === SetKde.s.layout) }
            delegate: SetRow { required property var modelData; width: ListView.view.width; text: modelData[1]; on: SetKde.s.layout === modelData[0]; onHit: SetKde.set("layout", modelData[0]) }
        }
        SetShortcuts {}
        SetField { Layout.fillWidth: true; icon: "input-keyboard-symbolic"; hint: T.tr("Try the keyboard here") } }
}
