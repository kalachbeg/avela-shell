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
    BackgroundEffect.blurRegion: Region { item: Theme.sheer && win.shown > .985 ? win.body : null; radius: 28 }      // like Pop.still: it does not follow the size
    property Item body: null
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    mask: Region { width: win.open ? win.width : 0; height: win.open ? win.height : 0 }
    onOpenChanged: { if (open) { if (shown === 0) screen = Ui.screen ?? Windows.screen ?? Quickshell.screens[0]; if (step === last) step = 0; again = Prefs.welcomed; before = null; friend = null; Colours.refresh(); if (Colours.st.mode) remember() } shown = open ? 1 : 0 }
    Appear on shown {}

    readonly property bool first: Prefs.ready && !Prefs.welcomed
    onFirstChanged: greet()
    Component.onCompleted: greet()
    Connections { target: Ui; function onLockedChanged() { win.greet() } }
    function greet() { if (first && !Ui.locked && Ui.popup === "") Ui.toggle("welcome", null) }

    // ---- the steps, each in a file of its own: a new one gets a line here. The first and the last stand in the middle with the sign
    readonly property var pages: [
        ["WelcomeHello.qml"],
        ["WelcomeKeys.qml", T.tr("Does your keyboard fit?"), T.tr("Write a few words, with the letters that are special in your language.")],
        ["WelcomeWallpapers.qml", T.tr("Choose a wallpaper"), T.tr("Your own pictures are in the settings.")],
        ["WelcomeColours.qml", T.tr("Choose your colour"), T.tr("Bar, menus, folders and icons follow it at once.")],
        ["WelcomeLook.qml", T.tr("How should things look?"), T.tr("Folders take on your colour, programs keep their own.")],
        ["WelcomeDesk.qml", T.tr("Your desktop"), T.tr("Look beside this window: it changes at once.")],
        ["WelcomeTerminal.qml", T.tr("Who greets you in the terminal?"), T.tr("For typed commands: rarely needed, but it can be good company.")],
        ["WelcomePrograms.qml", T.tr("Which programs would you like?"), T.tr("Tick as many as you want. They come in the background while you go on.")],
        ["WelcomeReady.qml", T.tr("Ready"), T.tr("Five things worth knowing:")]]
    readonly property int last: pages.length - 1
    property int step: 0      // stays where it was when the assistant is closed halfway
    readonly property bool aside: step > 0 && step < last
    property bool again: false      // not the first time
    function go(d) { const to = step + d; if (to > last) finish(); else if (to >= 0) step = to }
    function finish() {
        if (step < last && (!again || changed)) note.exec(["notify-send", "-a", T.tr("Welcome"), "-i", "avela-start", "--", T.tr("What you chose is kept"), T.tr("To go on later: Settings, Desktop, Welcome.")])
        Prefs.set("welcomed", true); Ui.close()
    }
    function leave(...command) { finish(); if (command.length) Quickshell.execDetached(command) }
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
    readonly property var tones: ["mode", "pick", "lastPalette", "custom", "parts", "style", "mark", "tones", "ground"]
    function now() { const f = (o, l) => l.reduce((r, k) => { r[k] = o[k]; return r }, {}); return { prefs: f(Prefs, kept), colour: f(Colours.st, tones), widgets: [Widgets.on, Widgets.list] } }
    function remember() { if (open && !before) before = now() }
    Connections { target: Colours; function onRead() { win.remember() } }
    property var friend: null      // greeting and figure of the terminal; its step fills this in, nobody else asks for them
    readonly property bool changed: before !== null && JSON.stringify(now()) !== JSON.stringify(before) || friend !== null && (friend[0] !== Pets.greeting || friend[1] !== Pets.figure)
    function undo() {
        Prefs.setAll(before.prefs)
        Colours.add(["look", JSON.stringify(before.colour)], () => true)
        Widgets.on = before.widgets[0]; Widgets.list = before.widgets[1]; Widgets.save()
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

    Rectangle { anchors.fill: parent; color: Qt.alpha(Theme.base, .3); opacity: win.shown * (win.aside ? 0 : 1); Behavior on opacity { Glide { duration: Theme.come } } }      // the desktop is seen as it is while you choose
    MouseArea { anchors.fill: parent }
    Loader { active: win.visible; anchors.fill: parent; focus: true; sourceComponent: face }

    Component { id: face; FocusScope {
        id: root; focus: true
        Component.onCompleted: { win.body = card; land() }
        function land() { const i = sheets.itemAt(win.step)?.page; if (i?.start) i.start.forceActiveFocus(); else next.forceActiveFocus() }      // Enter is enough to walk through all of it
        Keys.onEscapePressed: win.finish()
        Keys.onPressed: e => { if (e.key === Qt.Key_Backspace || (e.key === Qt.Key_Left && e.modifiers & Qt.AltModifier)) { win.go(-1); e.accepted = true } else if (e.key === Qt.Key_Right && e.modifiers & Qt.AltModifier && win.aside) { win.go(1); e.accepted = true } }
        Connections { target: win; function onStepChanged() { Qt.callLater(root.land) } }

        Item {
            id: card
            readonly property int side: root.width >= 960 ? 340 : 0
            readonly property int room: Math.min(root.width - 24, 600)
            property real wide: win.aside ? 0 : 1      // with the sign in the middle, or narrow at the side
            Behavior on wide { Glide { duration: Theme.come } }
            width: room + Math.round(side * wide); height: Math.min(root.height - 136, 640)      // bar and dock stay in sight
            x: Math.round((root.width - width) / 2 * wide + Math.max(12, Math.min(72, (root.width - room) * .05)) * (1 - wide)); anchors.verticalCenter: parent.verticalCenter; opacity: win.shown; scale: .94 + .06 * win.shown
            Accessible.role: Accessible.Dialog; Accessible.name: T.tr("Welcome")
            Surface { anchors.fill: parent; radius: 28; behind: Theme.material.mix(Behind.at(win.screen, card.x, card.y, card.width, card.height), Theme.base, .3) }
            ClippingRectangle {
                id: pane; width: Math.round(card.side * card.wide); height: parent.height; visible: width > 0; topLeftRadius: 28; bottomLeftRadius: 28; color: "transparent"
                Item {      // folds away towards the text, itself it does not change
                    anchors.right: parent.right; width: card.side; height: parent.height; opacity: card.wide
                    Rectangle {     // a soft light in the chosen colour behind it
                        anchors.fill: parent
                        gradient: Gradient { GradientStop { position: 0; color: Qt.alpha(Theme.accent, .05) } GradientStop { position: 1; color: Qt.alpha(Theme.accent, .36) } }
                    }
                    Logo {
                        anchors.centerIn: parent; width: 200; awake: win.open && pane.visible && !Mood.still
                        transform: Translate { y: (1 - win.shown) * 26 }
                        Accessible.role: Accessible.Graphic; Accessible.name: T.tr("The logo of Avela")
                    }
                    Text { x: 34; y: 34; text: "Avela"; color: Theme.ink; font.pixelSize: 30; font.weight: Font.DemiBold }
                }
            }
            Item {
                id: body; anchors { left: pane.right; top: parent.top; bottom: parent.bottom; leftMargin: 36; topMargin: 36; bottomMargin: 26 } width: card.room - 72
                Row {
                    spacing: 7; opacity: 1 - card.wide; visible: opacity > 0; Accessible.role: Accessible.StaticText; Accessible.name: T.tr("Step %1 of %2").replace("%1", win.step).replace("%2", win.last - 1)
                    Repeater { model: win.last - 1; Rectangle { required property int index; readonly property int n: index + 1; width: win.step === n ? 26 : 8; height: 8; radius: 4; color: n <= win.step ? Theme.accent : Qt.alpha(Theme.ink, .22); Behavior on width { Glide {} } Behavior on color { Tint { duration: Theme.settle } } } }
                }
                Repeater {
                    id: sheets
                    model: win.pages.length
                    FocusScope {
                        id: sheet
                        required property int index
                        readonly property var about: win.pages[index]
                        readonly property alias page: inside.item
                        readonly property bool on: win.step === index
                        readonly property real gone: Math.max(-1, Math.min(1, index - at))
                        property real at: win.step
                        Behavior on at { Glide {} }
                        y: index > 0 && index < win.last ? 22 : 0; width: body.width; height: body.height - y - 60; x: gone * 46; opacity: Math.max(0, 1 - Math.abs(gone) * 1.8); visible: opacity > 0; enabled: on
                        Text { id: head; width: parent.width; text: sheet.page?.heading ?? sheet.about[1] ?? ""; color: Theme.ink; font.pixelSize: 28; font.weight: Font.DemiBold; wrapMode: Text.Wrap; maximumLineCount: 2; elide: Text.ElideRight; textFormat: Text.PlainText; Accessible.role: Accessible.Heading; Accessible.name: text }
                        Text { id: sub; anchors { top: head.bottom; topMargin: 8 } width: parent.width; text: sheet.page?.words ?? sheet.about[2] ?? ""; color: Theme.dim; font.pixelSize: 15; lineHeight: 1.25; wrapMode: Text.Wrap; textFormat: Text.PlainText }
                        Loader { id: inside; anchors { top: sub.bottom; topMargin: 20; left: parent.left; right: parent.right; bottom: parent.bottom } source: active ? sheet.about[0] : ""; active: sheet.visible; onLoaded: if (sheet.on) Qt.callLater(root.land) }
                        Binding { target: inside.item; property: "win"; value: win; when: inside.item?.win !== undefined }
                    }
                }
                readonly property var here: sheets.itemAt(win.step)?.page ?? null
                WelcomeButton { anchors { left: parent.left; leftMargin: -14; bottom: parent.bottom } quiet: true; text: body.here?.aside ?? (win.step === 0 ? T.tr("Not now") : T.tr("Skip the rest")); visible: text !== ""; onHit: if (body.here?.turn) body.here.turn(); else if (win.step === 0) win.finish(); else win.step = win.last }
                Row {
                    anchors { right: parent.right; bottom: parent.bottom } spacing: 10; layoutDirection: Qt.RightToLeft
                    WelcomeButton { id: next; focus: true; main: true; visible: win.step > 0; text: win.step === win.last ? T.tr("Start using Avela") : body.here?.action || T.tr("Continue"); onHit: { if (body.here?.act) body.here.act(); win.go(1) } }
                    WelcomeButton { text: T.tr("Back"); visible: win.step > 0; onHit: win.go(-1) }
                }
            }
        }
    } }
}
