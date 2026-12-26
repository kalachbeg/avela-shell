import QtQuick

// What every widget knows: its entry in Widgets, how large it may be, and the colours for what is behind it. WidgetFrame.qml shows it on the desktop, the gallery and the settings show samples.
Item {
    id: me
    property var it: ({ kind: "", look: "", size: "m" })
    readonly property string look: it.look
    readonly property string size: it.size
    property var screen: null
    property bool seen: true         // somebody can see it: only then anything is asked or counted
    property bool sample: false      // in the gallery: with an example when there is nothing to show
    property bool plate: true        // it stands on a plate, not right on the wallpaper
    property string ground: "glass"  // none, glass, solid or tint: a coloured sheet
    property color ink: Theme.ink
    property color dim: Theme.dim
    property color tint: Theme.accent
    property color back: Theme.base  // the colour below
    // the lettering: what the user chose, or what the design wants. face("serif") in a design says its own wish
    function face(wish) { return Faces.family(it.face ?? wish ?? "plain") }
    function weight(wish) { return Faces.weight(it.face ?? wish ?? "plain") }
    function axes(wish, weight) { return Faces.axes(it.face ?? wish ?? "plain", weight) }
    property string words            // what a screen reader says
    property var more: []            // its own lines in the menu
    property bool busy: false        // has the keyboard for itself
    function hit() {}                // a click or the Enter key
    function change(what) { if (!sample) Widgets.change(it.id, what) }

    readonly property bool counts: seen && uses
    property bool uses: false        // shows the time
    property bool seconds: false
    onCountsChanged: Widgets.eyes += counts ? 1 : -1
    readonly property bool ticks: counts && seconds
    onTicksChanged: Widgets.quick += ticks ? 1 : -1
    Component.onDestruction: { if (counts) Widgets.eyes--; if (ticks) Widgets.quick-- }
}
