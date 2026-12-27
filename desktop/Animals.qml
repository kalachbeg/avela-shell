pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "I18n.js" as T

// The little animals: which there are, and which ones were let out, on the dock or in the top bar. Kept in ~/.config/avela/pets.json; without any nothing of them is loaded.
Singleton {
    id: root
    readonly property var cats: [["cat", T.tr("Orange")], ["british-cat", T.tr("British Shorthair")], ["scottish-cat", T.tr("Scottish Fold")], ["tuxedo-cat", T.tr("Tuxedo")], ["black-cat", T.tr("Black")], ["grey-cat", T.tr("Grey tabby")], ["siamese-cat", T.tr("Siamese")], ["calico-cat", T.tr("Calico")], ["white-cat", T.tr("White")]]
    readonly property var others: [["dog", T.tr("Dog")], ["husky-dog", T.tr("Grey dog")], ["black-dog", T.tr("Black dog")], ["fox", T.tr("Fox")], ["rabbit", T.tr("Rabbit")], ["brown-rabbit", T.tr("Brown rabbit")], ["duck", T.tr("Duck")], ["penguin", T.tr("Penguin")], ["hedgehog", T.tr("Hedgehog")]]
    readonly property var hangers: [["widow", T.tr("Black widow")], ["mamba", T.tr("Black mamba")]]
    readonly property var all: [...cats, ...others]
    readonly property var hang: hangers.map(h => h[0]).filter(h => (store.hang ?? []).includes(h))      // from the top bar
    function family(id) { return id.split("-").pop() }      // a breed plays as its kind does
    readonly property int most: 5      // in one place
    readonly property var dock: tidy(store.dock)
    readonly property var bar: tidy(store.bar)
    readonly property bool large: store.large
    readonly property bool toys: store.toys
    function tidy(l) { const r = []; for (const n of l ?? []) if (all.some(a => a[0] === n) && !r.includes(n) && r.length < most) r.push(n); return r }
    function name(id) { return [...all, ...hangers].find(a => a[0] === id)?.[1] ?? "" }
    function set(key, value) { store[key] = value; file.writeAdapter() }
    function turn(place, id) { const l = root[place]; set(place, l.includes(id) ? l.filter(x => x !== id) : [...l, id].slice(-most)) }
    function sheet(id) { return "file://" + Prefs.folder + "/assets/pets/" + id + ".png" }
    function sharp(w, h, dots) { return Qt.size(Math.round(w * dots), Math.round(h * dots)) }      // a sheet is read in the size it is shown at: crisp, and small in memory
    // one clock for all that moves of them, sixteen steps a second: five animals cost the pictures of one. Without anybody listening it stands still.
    property int ears: 0
    signal tick()
    Timer { interval: 60; repeat: true; running: root.ears > 0; onTriggered: root.tick() }
    FileView {
        id: file; path: Quickshell.env("HOME") + "/.config/avela/pets.json"; watchChanges: true; printErrors: false; onFileChanged: reload()
        JsonAdapter { id: store; property var dock: []; property var bar: []; property var hang: []; property bool large: false; property bool toys: true }
    }
}
