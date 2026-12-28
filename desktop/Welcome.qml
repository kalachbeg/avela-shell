import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import "I18n.js" as T

// The first start: a few calm steps at the side of the screen, and the desktop beside them changes at once. Later: settings, or  quickshell ipc -p <folder> call ui toggle welcome
PanelWindow {
    id: win
    readonly property bool open: Ui.popup === "welcome"
    property real shown: 0
    visible: open || shown > 0
    WlrLayershell.namespace: "utility"
    BackgroundEffect.blurRegion: Region { item: Theme.sheer && win.shown > .985 && !win.asked ? win.body : null; radius: 28 }      // like Pop.still: it does not follow the size
    property Item body: null
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open && !lost && !asked ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    mask: Region { width: win.open && !win.asked ? win.width : 0; height: win.open && !win.asked ? win.height : 0 }
    onOpenChanged: { if (open) { if (shown === 0) screen = Ui.screen ?? Windows.screen ?? Quickshell.screens[0]; if (step === last) step = 0; again = Prefs.welcomed; before = null; friend = null; speech = null; typed = null; Colours.refresh(); if (Colours.st.mode) remember() } shown = open ? 1 : 0 }
    Appear on shown {}

    readonly property bool first: Prefs.ready && !Prefs.welcomed
    onFirstChanged: greet()
    Component.onCompleted: greet()
    Connections { target: Ui; function onLockedChanged() { win.greet() } }
    // KDE's own welcome comes back with the windows of the last login, and two of them are one too many
    readonly property var other: first ? Windows.list.find(w => w.appId === "org.kde.plasma-welcome") ?? null : null
    onOtherChanged: if (other) Windows.close(other)
    // at a login the windows of the last one open after the card and take the keyboard with them: ask for it once more
    property bool lost: false
    // a password is asked for: that window stands in the middle, under this one. The card goes away until it is answered
    readonly property bool asked: open && Windows.list.some(w => /polkit|kwallet|ksecretd/i.test(w.appId))
    property real there: asked ? 0 : 1
    Behavior on there { Glide { duration: Theme.go } }
    readonly property string front: first && open ? Windows.active?.id ?? "" : ""
    onFrontChanged: if (front && !asked) { lost = true; regain.restart() }
    Timer { id: regain; interval: 120; onTriggered: win.lost = false }
    function greet() { if (first && !Ui.locked && Ui.popup === "") Ui.toggle("welcome", null) }

    // ---- the steps, each in a file of its own: a new one gets a line here. The first one, that with the pictures and the last stand in the middle
    readonly property var pages: [
        ["WelcomeHello.qml"],
        ["WelcomeKeys.qml", T.tr("Does your keyboard fit?"), T.tr("Write a few words, with the letters that are special in your language.")],
        ["", T.tr("Which picture would you like to look at every day?"), T.tr("The colours of the whole desktop come from it.")],
        ["WelcomeGlass.qml", T.tr("Glass or matte?"), T.tr("Look beside this window: it changes at once.")],
        ["WelcomeLook.qml", T.tr("Which icons do you like?"), T.tr("Folders take on your colour, programs keep their own.")],
        ["WelcomeDesk.qml", T.tr("Your desktop"), T.tr("Look beside this window: it changes at once.")],
        ["WelcomePrograms.qml", T.tr("Which programs would you like?"), T.tr("Tick as many as you want. They come in the background while you go on.")],
        ["WelcomeTerminal.qml", T.tr("Who greets you in the terminal?"), T.tr("For typed commands: rarely needed, but it can be good company.")],
        ["WelcomePets.qml", T.tr("Would you like a pet?"), T.tr("It lives on the dock, where it walks, plays and sleeps. Click it to stroke it.")],
        ["WelcomeReady.qml", T.tr("Ready"), T.tr("Everything can be changed later in the settings, and nobody needs the terminal for it.")]]
    readonly property int pictures: 2      // the step with the wallpapers, see WelcomeSlices.qml
    readonly property int last: pages.length - 1
    property int step: 0      // stays where it was when the assistant is closed halfway
    readonly property bool aside: step > 0 && step < last && step !== pictures
    property bool again: false      // not the first time
    function go(d) { const to = step + d; if (to > last) finish(); else if (to >= 0) step = to }
    function finish() {
        if (step < last && (!again || changed)) note.exec(["notify-send", "-a", T.tr("Welcome"), "-i", "avela-start", "--", T.tr("What you chose is kept"), T.tr("To go on later: Settings, Desktop, Welcome.")])
        Prefs.set("welcomed", true); Ui.close()
    }
    function leave(...command) { finish(); if (command.length) Start.go(command) }
    Process { id: note }
    Connections {      // the programs chosen here, long after the assistant was closed
        target: Get
        function onEnded() {
            const s = Get.s, names = l => l.map(Get.name).join(", "); if (win.open || s.why === "offline") return
            if (s.why === "space") note.exec(["notify-send", "-a", T.tr("Programs"), "-i", "dialog-warning", "--", T.tr("There is not enough room on the disk"), T.tr("Not fetched:") + " " + names(s.todo)])
            else if (s.failed.length) note.exec(["notify-send", "-a", T.tr("Programs"), "-i", "dialog-warning", "--", T.tr("Not all programs could be fetched"), T.tr("Try these in the store:") + " " + names(s.failed)])
            else if (s.done.length) note.exec(["notify-send", "-a", T.tr("Programs"), "-i", "emblem-success", "--", T.tr("Your programs are ready"), T.tr(Get.later ? "You find them in the start menu after the next login:" : "You find them in the start menu:") + " " + names(s.done)])
        }
    }

    // ---- how it was before, for those who only wanted to look
    property var before: null
    readonly property var kept: ["bar", "dock", "weather", "fall", "surface", "pane", "clear", "grain", "wallpaper"]
    readonly property var tones: ["mode", "pick", "lastPalette", "custom", "parts", "style", "mark", "tones", "ground", "power"]
    function now() { const f = (o, l) => l.reduce((r, k) => { r[k] = o[k]; return r }, {}); return { prefs: f(Prefs, kept), colour: f(Colours.st, tones), widgets: [Widgets.on, Widgets.list], pets: ["dock", "bar", "hang"].map(p => Animals[p]) } }
    function remember() {
        if (!open || before) return
        before = now()
        prefer()
    }
    function prefer() { if (before && !again && !Prefs.wallpaper && Picture.found.startsWith("/usr/share/")) Prefs.set("wallpaper", Theme.home + "/.local/share/wallpapers/avela-ridges.jpg") }      // nobody chose the one that came with the system; a picture of your own stays
    Connections { target: Colours; function onRead() { win.remember() } }
    Connections { target: Picture; function onFoundChanged() { win.prefer() } }
    property var friend: null      // greeting and figure of the terminal; its step fills this in, nobody else asks for them
    property var speech: null      // the language of the shell and of the system, filled in by the first step
    property var typed: null       // keyboards and shortcuts, by the second
    property string keysNow: ""
    readonly property bool changed: before !== null && JSON.stringify(now()) !== JSON.stringify(before) || friend !== null && (friend[0] !== Pets.greeting || friend[1] !== Pets.figure) || speech !== null && speech.tongue !== Prefs.language || typed !== null && (typed.boards.join() !== SetKde.boards.join() || typed.mode !== keysNow)
    function undo() {
        Prefs.setAll(before.prefs)
        Colours.add(["look", JSON.stringify(before.colour)], () => true)
        Widgets.on = before.widgets[0]; Widgets.list = before.widgets[1]; Widgets.save()
        before.pets.forEach((l, i) => { const p = ["dock", "bar", "hang"][i]; if (Animals[p].join() !== l.join()) Animals.set(p, l) })
        if (speech) { Prefs.set("language", speech.tongue); if (speech.moved) SetHelp.account.run(["back", JSON.stringify(speech.was)]); speech = Object.assign({}, speech, { moved: false }) }
        if (typed) {
            if (typed.boards.join() !== SetKde.boards.join()) SetKde.board(typed.boards)
            if (!typed.key !== !SetKde.s.layoutkey) SetKde.boardSwitch(!!typed.key)
            if (typed.mode !== keysNow) { keysNow = typed.mode; Quickshell.execDetached(["python3", "-I", Prefs.folder + "/session/shortcuts.py", typed.mode]) }
        }
        if (friend) { Pets.set("figure", friend[1]); Pets.set("greeting", friend[0]) }
    }
    function recommend() {
        Prefs.setAll({ bar: "full", dock: "away", weather: "off", surface: "glass" })
        const s = Colours.st
        if (s.mode !== "auto" || Object.keys(s.parts).length) Colours.choose("auto")
        if (s.tones !== "natural") Colours.mix("natural")
        if (s.style !== "normal" && s.styles.includes("normal")) Colours.style("normal")
        step = last
    }

    Rectangle { anchors.fill: parent; color: Qt.alpha(Theme.base, .3); opacity: win.shown * (win.step === 0 || win.step === win.last ? 1 : 0); Behavior on opacity { Glide { duration: Theme.come } } }      // the desktop is seen as it is while you choose
    MouseArea { anchors.fill: parent }
    Loader { active: win.visible; anchors.fill: parent; focus: true; sourceComponent: face }

    Component { id: face; FocusScope {
        id: root; focus: true
        Component.onCompleted: { win.body = card; land() }
        function land() { const i = sheets.itemAt(win.step)?.page; if (i?.start) i.start.forceActiveFocus(); else next.forceActiveFocus() }      // Enter is enough to walk through all of it
        Keys.onEscapePressed: win.finish()
        Keys.onPressed: e => { if (e.key === Qt.Key_Backspace || (e.key === Qt.Key_Left && e.modifiers & Qt.AltModifier)) { win.go(-1); e.accepted = true } else if (e.key === Qt.Key_Right && e.modifiers & Qt.AltModifier && win.step < win.last) { win.go(1); e.accepted = true } }
        Connections { target: win; function onStepChanged() { Qt.callLater(root.land) } }

        Item {
            id: card
            readonly property int room: Math.min(root.width - 24, 600)
            readonly property int most: Math.max(room, Math.min(root.width - 96, 1080))
            readonly property int tall: Math.round(Math.min(most * .36, root.height * .42))      // of the pictures
            readonly property int full: Math.max(room, Math.min(root.width - 96, 860))      // of the last step
            property real wide: win.step === win.pictures ? 1 : 0      // with the pictures, or narrow with one step
            property real broad: win.step === win.last ? 1 : 0
            property real mid: win.aside ? 0 : 1      // in the middle, or at the side
            Behavior on wide { Glide { duration: Theme.come } }
            Behavior on broad { Glide { duration: Theme.come } }
            Behavior on mid { Glide { duration: Theme.come } }
            width: room + Math.round((most - room) * wide + (full - room) * broad); height: Math.round(Math.min(root.height - 136, 640 - 60 * broad) * (1 - wide) + Math.min(root.height - 136, tall + 244) * wide)      // bar and dock stay in sight
            x: Math.round((root.width - width) / 2 * mid + Math.max(12, Math.min(72, (root.width - room) * .05)) * (1 - mid)); anchors.verticalCenter: parent.verticalCenter; opacity: win.shown * win.there; scale: .94 + .06 * win.shown
            Accessible.role: Accessible.Dialog; Accessible.name: T.tr("Welcome")
            Surface { anchors.fill: parent; radius: 28; behind: Theme.material.mix(Behind.at(win.screen, card.x, card.y, card.width, card.height), Theme.base, .3) }
            ClippingRectangle {      // the pictures, from side to side; they fold away upwards when the steps begin
                id: pane; width: parent.width; height: Math.round(card.tall * card.wide); visible: height > 0; topLeftRadius: 28; topRightRadius: 28; color: "black"
                Loader { active: win.step === win.pictures || pane.visible; width: card.most; height: card.tall; anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom } sourceComponent: WelcomeSlices { enabled: win.step === win.pictures } }
            }
            Item {
                id: body; anchors { left: parent.left; top: pane.bottom; bottom: parent.bottom; leftMargin: 36; topMargin: 32; bottomMargin: 26 } width: card.width - 72
                Row {
                    spacing: 7; opacity: win.step > 0 && win.step < win.last ? 1 : 0; visible: opacity > 0; Behavior on opacity { Glide { duration: Theme.quick } } Accessible.role: Accessible.StaticText; Accessible.name: T.tr("Step %1 of %2").replace("%1", win.step).replace("%2", win.last - 1)
                    Repeater { model: win.last - 1; Rectangle { required property int index; readonly property int n: index + 1; width: win.step === n ? 26 : 8; height: 8; radius: 4; color: n <= win.step ? Theme.accent : Qt.alpha(Theme.ink, .22); Behavior on width { Glide {} } Behavior on color { Tint { duration: Theme.settle } } } }
                }
                Repeater {
                    id: sheets
                    model: win.pages.length; onItemAdded: body.made++
                    FocusScope {
                        id: sheet
                        required property int index
                        readonly property var about: win.pages[index]
                        readonly property alias page: inside.item
                        readonly property bool on: win.step === index
                        readonly property real gone: Math.max(-1, Math.min(1, index - at))
                        property real at: win.step
                        Behavior on at { Glide {} }
                        y: index > 0 && index < win.last ? 22 : 0; width: (index === win.pictures ? card.most : index === win.last ? card.full : card.room) - 72; height: body.height - y - 60; x: gone * 46; opacity: Math.max(0, 1 - Math.abs(gone) * 1.8); visible: opacity > 0; enabled: on
                        Text { id: head; width: parent.width; text: sheet.page?.heading ?? sheet.about[1] ?? ""; color: Theme.ink; font.pixelSize: 28; font.weight: Font.DemiBold; wrapMode: Text.Wrap; maximumLineCount: 2; elide: Text.ElideRight; textFormat: Text.PlainText; Accessible.role: Accessible.Heading; Accessible.name: text }
                        Text { id: sub; y: head.text ? head.height + 8 : 0; width: parent.width; text: sheet.page?.words ?? sheet.about[2] ?? ""; color: Theme.dim; font.pixelSize: 15; lineHeight: 1.25; wrapMode: Text.Wrap; textFormat: Text.PlainText }
                        Loader { id: inside; anchors { top: parent.top; topMargin: sub.text ? sub.y + sub.height + 20 : sub.y; left: parent.left; right: parent.right; bottom: parent.bottom } source: active ? sheet.about[0] : ""; active: sheet.visible; onLoaded: if (sheet.on) Qt.callLater(root.land) }
                        Binding { target: inside.item; property: "win"; value: win; when: inside.item?.win !== undefined }
                    }
                }
                property int made: 0      // itemAt does not tell when they come
                readonly property var here: made ? sheets.itemAt(win.step)?.page ?? null : null
                WelcomeButton { anchors { left: parent.left; leftMargin: -14; bottom: parent.bottom } quiet: true; text: body.here?.aside ?? (win.step === 0 ? T.tr("Not now") : T.tr("Skip the rest")); visible: text !== ""; onHit: if (body.here?.turn) body.here.turn(); else if (win.step === 0) win.finish(); else win.step = win.last }
                Row {
                    anchors { right: parent.right; bottom: parent.bottom } spacing: 10; layoutDirection: Qt.RightToLeft
                    WelcomeButton { id: next; focus: true; main: true; text: win.step === win.last ? T.tr("Start using Avela") : body.here?.action || T.tr("Continue"); onHit: { if (body.here?.act) body.here.act(); win.go(1) } }
                    WelcomeButton { text: T.tr("Back"); visible: win.step > 0; onHit: win.go(-1) }
                    WelcomeButton { text: T.tr("Use what we recommend"); visible: win.step === 0; onHit: win.recommend() }
                }
            }
        }
    } }
}
