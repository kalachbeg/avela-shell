import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "I18n.js" as T

SetPage {
    id: keys
    property var layouts: []
    property string list: ""      // the list of layouts is open: change (the only one) or add
    function open(what) { list = list === what ? "" : what; if (list) { find.text = ""; find.input.forceActiveFocus(); Qt.callLater(() => { keys.show(board, true); if (list === "change") names.positionViewAtIndex(names.model.findIndex(l => l[0] === SetKde.boards[0]), ListView.Center) }) } }
    function take(id) { if (list === "change") SetKde.board([id]); else if (!SetKde.boards.includes(id)) SetKde.board([...SetKde.boards, id]); list = "" }
    function called(id) { return layouts.find(l => l[0] === id)?.[1] ?? id.toUpperCase() }
    Process { running: true; command: ["python3", "-I", SetKde.helper, "layouts"]; stdout: StdioCollector { onStreamFinished: { try { keys.layouts = JSON.parse(text) } catch (e) { console.warn("layouts:", e) } } } }
    SetCard { id: mouse; icon: "input-mouse"; title: T.tr("Mouse")
        property string part: ""; property string error: ""; property bool fresh: false      // the scrolling inside KWin: no, yes, old; put in place just now
        readonly property var admin: SetHelp.admin
        readonly property bool busy: admin.working && ["add", "drop"].includes(admin.now?.[0][0]) && admin.now[0][1] === "scroll"
        function act(what) { error = ""; fresh = false; admin.run([what, "scroll"]) }
        Component.onCompleted: admin.run(["parts"])
        Connections { target: mouse.admin; function onSaid(args, d) { if (d.parts) mouse.part = d.parts.scroll; if (args[1] === "scroll") { mouse.error = d.error ?? ""; mouse.fresh = !d.error && args[0] === "add" } } }
        SetLine { text: T.tr("Speed") }
        SetSlide { name: T.tr("Speed"); icon: "input-mouse-symbolic"; value: (SetKde.s.speed + 1) / 2; onMoved: v => SetKde.set("speed", Math.round((v * 2 - 1) * 100) / 100) }
        RowLayout { Layout.fillWidth: true; Layout.topMargin: -8; Text { text: T.tr("Slow"); color: Theme.dim; font.pixelSize: 11 } Item { Layout.fillWidth: true } Text { text: T.tr("Quick"); color: Theme.dim; font.pixelSize: 11 } }
        SetLine { text: T.tr("Acceleration"); sub: T.tr("Turn off for even movement in games"); SetSwitch { name: T.tr("Acceleration"); on: SetKde.s.accel; onHit: SetKde.set("accel", !on) } }
        SetLine { text: T.tr("Speed of the wheel"); sub: "× " + T.here().toString(SetKde.s.wheel ?? 1, "f", 2) }
        SetSlide { name: T.tr("Speed of the wheel"); icon: "input-mouse-symbolic"; value: ((SetKde.s.wheel ?? 1) - .25) / 2.75; onMoved: v => SetKde.set("wheel", Math.round((v * 2.75 + .25) * 4) / 4) }
        SetLine { text: T.tr("Scroll with the middle button"); sub: T.tr("Hold it and move the mouse. Off by itself in games and in programs that need the button, such as Blender"); SetSwitch { name: T.tr("Scroll with the middle button"); on: Prefs.middle; onHit: Prefs.set("middle", !on) } }
        SetNote { text: T.tr(mouse.error) }
        SetNote { bad: false; text: mouse.fresh ? T.tr("Done. It works from the next login.") : "" }
        SetWait { visible: mouse.busy; step: mouse.admin.step; word: T.tr("This takes a few seconds") }
        SetLine { visible: Prefs.middle && ["no", "old"].includes(mouse.part) && !mouse.busy; text: T.tr("Let it scroll on by itself"); sub: T.tr("As on Windows: the further you move the mouse, the faster, until you let go. It needs one small file in the system, so a window asks for your password.") }
        SetWays {
            visible: Prefs.middle && ["no", "old"].includes(mouse.part) && !mouse.busy; usable: !mouse.admin.working; word: mouse.part === "old" ? T.tr("Renew it") : T.tr("Set it up"); onDone: mouse.act("add")
            command: Prefs.folder + "/session/part.sh add scroll"; about: T.tr("part.sh gives the administrator a copy of one file and puts it into /etc/libinput/plugins. sudo asks for your password first.")
        }
        SetLine { visible: ["yes", "old"].includes(mouse.part) && !mouse.busy; text: T.tr("Scrolls on by itself"); sub: T.tr("A small part of the system. Without it the page only follows the mouse."); SetSure { word: T.tr("Take it away"); usable: !mouse.admin.working; onDone: mouse.act("drop") } }
        SetLine { text: T.tr("Natural scrolling"); sub: T.tr("Content follows the finger, as on a phone"); SetSwitch { name: T.tr("Natural scrolling"); on: SetKde.s.natural; onHit: SetKde.set("natural", !on) } } }
    SetPointer {}
    SetCard { icon: "preferences-desktop-touchpad"; title: T.tr("Touchpad"); visible: SetKde.s.touchpad
        SetLine { text: T.tr("Natural scrolling"); sub: T.tr("Content follows the finger, as on a phone"); SetSwitch { name: T.tr("Touchpad") + ", " + T.tr("Natural scrolling"); on: SetKde.s.touchnatural; onHit: SetKde.set("touchnatural", !on) } } }
    SetCard { id: board; icon: "input-keyboard"; title: T.tr("Keyboard")
        Repeater { model: SetKde.boards; SetLine {
            id: one; required property string modelData
            required property int index
            readonly property int all: SetKde.boards.length
            text: keys.called(modelData); sub: all > 1 && index === 0 ? T.tr("The main one") : ""
            SetPill { visible: one.all === 1; text: T.tr("Change"); on: keys.list === "change"; onHit: keys.open("change") }
            SetPill { visible: one.index > 0; text: T.tr("Make it the main one"); Accessible.name: text + ": " + one.text; onHit: SetKde.mainBoard(one.modelData) }
            SetPill { visible: one.all > 1; text: T.tr("Remove"); Accessible.name: text + ": " + one.text; onHit: SetKde.board(SetKde.boards.filter(l => l !== one.modelData)) }
        } }
        SetLine { visible: SetKde.boards.length < 4; text: T.tr("Another keyboard language"); sub: SetKde.boards.length > 1 ? "" : T.tr("For writing in two languages, such as Danish and Turkish"); SetPill { text: T.tr("Add"); on: keys.list === "add"; Accessible.name: T.tr("Another keyboard language") + ": " + text; onHit: keys.open("add") } }
        SetField { id: find; visible: keys.list !== ""; Layout.fillWidth: true; icon: "search-symbolic"; hint: T.tr("Search"); input.Keys.onEscapePressed: keys.list = ""; onAccepted: if (text && names.count) keys.take(names.model[0][0]) }
        ListView {      // without a search only the main ones, not every variant
            id: names; visible: keys.list !== ""; Layout.fillWidth: true; implicitHeight: find.text ? Math.min(230, contentHeight) : 230; clip: true; spacing: 4; boundsBehavior: Flickable.StopAtBounds
            model: { const left = keys.layouts.filter(l => keys.list === "change" || !SetKde.boards.includes(l[0]))
                return find.text.trim() ? SetKde.seek(left, find.text) : left.filter(l => !l[0].includes("(") || l[0] === SetKde.boards[0]) }
            delegate: SetRow { required property var modelData; width: ListView.view.width; text: modelData[1]; on: SetKde.boards.includes(modelData[0]); onHit: keys.take(modelData[0]) }
        }
        SetLine { id: way; visible: SetKde.boards.length > 1; text: T.tr("Switch with %1").replace("%1", SetKde.boardKey || "Alt+Shift"); sub: T.tr("A click on the letters in the bar does the same"); SetSwitch { name: way.text; on: SetKde.s.layoutkey !== ""; onHit: SetKde.boardSwitch(!on) } }
        SetShortcuts {}
        SetField { Layout.fillWidth: true; icon: "input-keyboard-symbolic"; hint: T.tr("Try the keyboard here") } }
    SetCard { SetLine { icon: "preferences-desktop-accessibility"; text: T.tr("Easier to see, hear and type"); sub: T.tr("Keys one after the other instead of together, a flash instead of a sound, a voice that reads aloud"); SetPill { text: T.tr("More settings"); Accessible.name: text + ": " + T.tr("Easier to see, hear and type"); onHit: Quickshell.execDetached(["kcmshell6", "kcm_access"]) } } }
}
