pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Game mode: the wishes in ~/.config/avela/game.json, and whether it is on right now. GameWatch in the shell does the work.
Singleton {
    id: root
    property alias auto: store.auto
    property alias effects: store.effects
    property alias power: store.power
    property alias awake: store.awake
    property alias yes: store.yes      // programs that count as games, by their id
    function set(key, value) { store[key] = value; file.writeAdapter() }
    function turn(id) { set("yes", yes.includes(id) ? yes.filter(x => x !== id) : [...yes, id]) }

    property bool hand: false       // turned on by hand, until it is turned off
    property string found: ""       // the game that fills the screen, by its window
    property string name: ""        // what it is called
    property string skipped: ""     // turned off by hand while this one runs
    readonly property bool on: hand || auto && found !== "" && found !== skipped
    function press() { if (on) { hand = false; skipped = found } else if (found !== "" && auto) skipped = ""; else hand = true }

    FileView {
        id: file; path: Quickshell.env("HOME") + "/.config/avela/game.json"; watchChanges: true; printErrors: false; onFileChanged: reload()
        JsonAdapter { id: store; property bool auto: true; property bool effects: true; property bool power: true; property bool awake: true; property var yes: [] }
    }
}
