pragma Singleton
import QtQuick
import Quickshell
import "I18n.js" as T

// The lettering a widget can have. A font of ours is read when the first widget asks for it, and not before.
Singleton {
    id: root
    // id, name, file (none: the system has it), and the weight for large letters
    readonly property var all: [
        { id: "plain", name: T.tr("Plain"), family: Qt.application.font.family, weight: 500 },
        { id: "grotesk", name: T.tr("Lively"), file: "BricolageGrotesque", weight: 700 },
        { id: "serif", name: T.tr("Elegant"), file: "InstrumentSerif", weight: 400 },
        { id: "tall", name: T.tr("Tall"), file: "BigShoulders", weight: 800 },
        { id: "wide", name: T.tr("Wide"), file: "Unbounded", weight: 600 },
        { id: "dots", name: T.tr("Dots"), file: "Doto", weight: 900 },
        { id: "pixel", name: T.tr("Pixels"), file: "PixelifySans", weight: 500 },
        { id: "hand", name: T.tr("Handwriting"), file: "Caveat", weight: 600 },
        { id: "mono", name: T.tr("Terminal"), family: "JetBrains Mono", weight: 500 }
    ]
    property var there: ({})      // id: FontLoader
    function find(id) { return all.find(f => f.id === id) ?? null }
    // the family to write with; until a font of ours is there it is the one of the desktop. Asking for it brings it
    function family(id) {
        const f = find(id); if (!f || !f.file) return f?.family ?? all[0].family
        const l = there[id]; if (!l) { Qt.callLater(bring, id); return all[0].family }
        return l.status === FontLoader.Ready ? l.font.family : all[0].family
    }
    // these fonts hold every weight in one file and only listen to the name of the axis; the dots are round ones
    function axes(id, weight) { return find(id)?.file && id !== "serif" ? { wght: weight, ROND: 100 } : ({}) }
    function weight(id) { return find(id)?.weight ?? 500 }
    function bring(id) {
        const f = find(id); if (there[id] || !f?.file) return
        const url = n => "file://" + Prefs.folder + "/assets/fonts/" + n + ".ttf", t = Object.assign({}, there)
        t[id] = loader.createObject(root, { source: url(f.file) }); if (id === "serif") loader.createObject(root, { source: url(f.file + "-Italic") })
        there = t
    }
    Component { id: loader; FontLoader {} }
}
