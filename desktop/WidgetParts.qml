import QtQuick

// What a widget shows can be chosen in its menu: "all" has [id, name] of each part, "usual" those that are there until something was chosen.
QtObject {
    id: p
    required property var of      // the widget
    property var all: []
    property var usual: all.map(a => a[0])
    readonly property var on: of.it.parts ?? usual
    readonly property var entries: of.sample ? [] : all.map(a => ({ text: a[1], on: on.includes(a[0]), run: () => of.change({ parts: on.includes(a[0]) ? on.filter(n => n !== a[0]) : [...on, a[0]] }) }))
    function has(n) { return on.includes(n) }
}
