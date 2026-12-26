import QtQuick
import Quickshell

// How a panel comes and goes. The window stays for as long as something can be seen, but clicks and keys go to what is below from the moment it closes;
// opened again halfway it turns around where it is. On its own a panel grows and fades; one with a form (Joined.qml) is poured out of the bar.
//   Pop { id: pop; win: win; name: "control"; onOpened: ... }
//   visible: pop.there; mask: pop.mask; focus while pop.on; on the box: opacity: pop.fade; transform: Scale { xScale: pop.size; ... }
QtObject {
    id: pop
    required property var win
    property string name
    property var place: Ui.screen ?? Quickshell.screens[0]
    property var form: null
    readonly property bool wanted: Ui.popup === name
    property bool on: false
    readonly property bool there: on || shown > 0 || before !== null
    signal opened()
    function sync() {
        if (!wanted) { on = false; if (before && !up) { before.leave(); before = null; form.was = null } return }
        if (win.screen !== place) win.screen = place
        from = Ui.from; bare = Ui.bare
        if (form) {
            const h = Ui.hung
            if (h && h !== pop && h.shown > 0 && h.win.screen === place && !h.handed && h.edge === edge && shown === 0) { form.was = h.form.now; h.handed = true; before = h }
            Ui.hung = pop
        }
        on = true; opened()
    }
    onWantedChanged: sync()
    Component.onCompleted: if (wanted) sync()

    // it starts moving when the window is on the screen, so that the beginning is not lost
    readonly property bool up: on && (win.backingWindowVisible || Theme.pace === 0)
    onUpChanged: {
        if (up && before) { before.leave(); before = null }
        if (handed) return
        if (!up && form?.hold()) jump(1)
        shown = up ? 1 : 0
    }
    property var before: null       // the panel this one takes over from; it stays until this one is on the screen
    property bool handed: false
    function leave() { handed = false; jump(0) }
    function jump(to) { loose = true; shown = to; loose = false }
    property bool loose: false
    property real shown: 0
    Behavior on shown {
        id: way; enabled: !pop.loose
        NumberAnimation { duration: way.targetValue > 0 ? pop.form ? Theme.ms(400) : Theme.come : pop.form ? Theme.ms(240) : Theme.go; easing { type: pop.form ? Easing.Linear : Easing.BezierSpline; bezierCurve: Theme.glide } }
    }
    readonly property real fade: Math.min(1, shown * 1.6)
    readonly property real size: .9 + .1 * shown
    readonly property bool still: shown > .985      // blur behind it only then: it cannot fade
    readonly property Region mask: on ? null : nothing
    readonly property Region nothing: Region {}

    // ---- the bar and what hangs from it are one pane: the bar finds the colour that both can be read on, see TopBar.qml
    readonly property color behind: form && there ? Behind.at(win.screen, form.x, form.y, form.width, form.height) : Theme.material.worst
    readonly property color tone: !bare && Ui.bars[place?.name] ? Ui.bars[place.name].tone : Theme.glass(behind)

    // ---- where it hangs: at the bar, or at the edge of the screen when there is no bar to be seen
    // kept from the moment it opened: the next panel may already have its own
    property bool bare: false
    property var from: [0, 0]
    readonly property real edge: bare ? 0 : Ui.bars[place?.name]?.low ?? 44
    readonly property real first: bare ? 0 : Ui.bars[place?.name]?.side ?? 8
    readonly property real last: win.width - first
}
