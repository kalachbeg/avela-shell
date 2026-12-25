//@ pragma UseQApplication
//@ pragma IconTheme Avela
//@ pragma AppId avela-settings
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import "I18n.js" as T

// The settings of Avela as a shell of its own. AVELA_PAGE=sound opens it on that page.
ShellRoot {
    id: root
    readonly property var pages: [["look", "preferences-desktop-color", T.tr("Appearance"), look], ["wallpaper", "preferences-desktop-wallpaper", T.tr("Wallpaper image"), wallpaper], ["desktop", "user-desktop", T.tr("Desktop"), desktop],
        ["screen", "video-display", T.tr("Display"), screen], ["sound", "preferences-desktop-sound", T.tr("Sound"), sound], ["network", "preferences-system-network", T.tr("Network"), network], ["bluetooth", "preferences-system-bluetooth", "Bluetooth", bluetooth],
        ["input", "input-mouse", T.tr("Mouse and keyboard"), input], ["about", "computer", T.tr("System"), about]]
    // what the search finds: [text, page]
    readonly property var words: [...pages.map(p => [p[2], p[0]]), [T.tr("Colours"), "look"], [T.tr("Animations"), "look"], [T.tr("Top bar"), "desktop"], [T.tr("Weather on the desktop"), "desktop"], [T.tr("Night light"), "desktop"], [T.tr("Do not disturb"), "desktop"], [T.tr("Notifications"), "desktop"],
        [T.tr("Resolution"), "screen"], [T.tr("Size"), "screen"], [T.tr("Brightness"), "screen"], [T.tr("Playback"), "sound"], [T.tr("Microphone"), "sound"], ["Wi-Fi", "network"], [T.tr("Password"), "network"], [T.tr("Devices"), "bluetooth"],
        [T.tr("Speed"), "input"], [T.tr("Acceleration"), "input"], [T.tr("Natural scrolling"), "input"], [T.tr("Keyboard"), "input"], [T.tr("Processor"), "about"], [T.tr("Graphics"), "about"], [T.tr("Memory"), "about"]]
    property int page: Math.max(0, pages.findIndex(p => p[0] === Quickshell.env("AVELA_PAGE")))
    function fold(t) { return t.toLowerCase().replace(/\u0307/g, "").replace(/ı/g, "i") }      // Turkish i
    readonly property var found: q.text.trim() ? words.filter(w => fold(w[0]).includes(fold(q.text.trim()))) : []
    function open(name) { q.text = ""; const i = pages.findIndex(p => p[0] === name); if (i >= 0) page = i }

    // quickshell ipc -p <this file> call settings open sound   shows that page, and the window when it is behind or put away
    IpcHandler { target: "settings"; function open(page: string): void { root.open(page); const w = Windows.list.find(x => x.appId === "avela-settings"); if (w && !w.active) Windows.click(w) } function page(): string { return root.pages[root.page][0] } }

    Component.onCompleted: Quickshell.watchFiles = false      // an update of the files must not interrupt a screen change
    // the shell and this window both set the night light; after quick clicks the last word counts
    Connections { target: Prefs; function onNightChanged() { settle.restart() } }
    Timer { id: settle; interval: 600; onTriggered: Prefs.showNight() }

    // finish what was clicked, then leave
    property bool leaving: false
    onLeavingChanged: if (SetHypr.trial) SetHypr.undo()
    property bool painting: false      // the colour engine is at work
    Connections { target: Colours; function onStChanged() { root.painting = true } function onRead() { root.painting = false } }
    readonly property bool done: leaving && !SetHypr.busy && !SetHypr.trial && !painting && !settle.running
    onDoneChanged: if (done) Qt.callLater(Qt.quit)

    FloatingWindow {
        id: win
        implicitWidth: 980; implicitHeight: 680; minimumSize: Qt.size(760, 520); title: T.tr("Settings"); color: Qt.alpha(Theme.base, 1)
        onClosed: root.leaving = true

        Rectangle {
            id: side; width: 230; height: parent.height; color: Qt.alpha(Theme.ink, .035)
            SetField {
                id: q; x: 14; y: 16; width: parent.width - 28; icon: "search-symbolic"; hint: T.tr("Search settings"); input.focus: true
                input.Keys.onEscapePressed: text = ""; onAccepted: if (root.found.length) root.open(root.found[0][1])
            }
            Column {
                x: 10; y: 66; width: parent.width - 20; spacing: 2
                Repeater {
                    model: root.pages
                    Rectangle {
                        id: nav
                        required property var modelData
                        required property int index
                        readonly property bool on: root.page === index && !q.text
                        width: parent.width; height: 42; radius: 12; border { width: activeFocus ? 2 : 0; color: Theme.ink } color: on ? Qt.alpha(Theme.fill, .32) : over.containsMouse ? Qt.alpha(Theme.ink, .06) : "transparent"
                        activeFocusOnTab: true; Accessible.role: Accessible.PageTab; Accessible.name: modelData[2]; Accessible.selectable: true; Accessible.selected: on; Accessible.focusable: true
                        Accessible.onPressAction: root.open(modelData[0])
                        Keys.onSpacePressed: root.open(modelData[0]); Keys.onReturnPressed: root.open(modelData[0]); Keys.onDownPressed: nextItemInFocusChain().forceActiveFocus(); Keys.onUpPressed: nextItemInFocusChain(false).forceActiveFocus()
                        Icon { x: 12; anchors.verticalCenter: parent.verticalCenter; implicitSize: 22; name: nav.modelData[1] }
                        Text { x: 46; width: parent.width - 54; elide: Text.ElideRight; anchors.verticalCenter: parent.verticalCenter; text: nav.modelData[2]; color: Theme.ink; font.pixelSize: 14; font.weight: nav.on ? Font.DemiBold : Font.Normal }
                        MouseArea { id: over; anchors.fill: parent; hoverEnabled: true; onClicked: root.open(nav.modelData[0]) }
                    }
                }
            }
        }
        Text { x: side.width + 24; y: 22; text: q.text ? T.tr("Search") : root.pages[root.page][2]; color: Theme.ink; font.pixelSize: 24; font.weight: Font.DemiBold }
        Loader { x: side.width; y: 70; width: parent.width - side.width; height: parent.height - 70; sourceComponent: q.text ? results : root.pages[root.page][3] }
    }

    Component { id: results; SetPage {
        Repeater { model: root.found; SetRow { required property var modelData; readonly property string where: root.pages.find(p => p[0] === modelData[1])[2]; text: modelData[0] + (where === modelData[0] ? "" : "  ·  " + where); onHit: root.open(modelData[1]) } }
        Text { visible: root.found.length === 0; text: T.tr("No results"); color: Theme.dim; font.pixelSize: 14 } } }

    Component { id: look; SetPage {
        SetCard { SetColours { Layout.fillWidth: true } }
        SetCard { ColourParts { Layout.fillWidth: true } }
        SetCard { visible: SetHypr.s.ready; SetLine { text: T.tr("Animations"); sub: T.tr("Windows open, close and slide softly"); SetSwitch { name: T.tr("Animations"); on: SetHypr.s.animations; onHit: SetHypr.set("animations", !on) } } } } }

    Component { id: wallpaper; SetWallpapers {} }

    Component { id: desktop; SetPage {
        SetCard { SetLine { text: T.tr("Welcome"); sub: T.tr("Colour, icons and wallpaper in a few steps"); SetPill { text: T.tr("Show it"); onHit: Quickshell.execDetached(["quickshell", "ipc", "-p", Prefs.folder + "/desktop/shell.qml", "call", "ui", "toggle", "welcome"]) } } }
        SetCard {
            SetLine { text: T.tr("Top bar"); sub: T.tr("Hidden appears when the pointer reaches the screen edge."); SetChoice { model: [["full", T.tr("Bar")], ["hidden", T.tr("Hidden")]]; value: Prefs.bar; onPick: v => Prefs.set("bar", v) } }
            SetLine { text: T.tr("Weather on the desktop"); SetChoice { model: [["off", T.tr("Off")], ["snow", T.tr("Snow")], ["rain", T.tr("Rain")]]; value: Prefs.weather; onPick: v => Prefs.set("weather", v) } } }
        SetCard {
            SetLine { text: T.tr("Night light"); sub: T.tr("Easier on the eyes in the evening"); SetSwitch { name: T.tr("Night light"); on: Prefs.night; onHit: Prefs.set("night", !on) } }
            SetLine { text: T.tr("Do not disturb"); sub: T.tr("No messages appear until you turn it off"); SetSwitch { name: T.tr("Do not disturb"); on: Prefs.quiet; onHit: Prefs.set("quiet", !on) } } } } }

    Component { id: screen; SetScreens {} }

    component Devices: Repeater {
        property bool out
        readonly property var chosen: out ? Pipewire.preferredDefaultAudioSink ?? Sound.sink : Pipewire.preferredDefaultAudioSource ?? Sound.source
        model: ScriptModel { values: Pipewire.nodes.values.filter(n => n.audio && !n.isStream && n.isSink === out) }
        SetRow { required property var modelData; text: modelData.description || modelData.nickname || modelData.name; on: modelData === chosen; onHit: { if (out) Pipewire.preferredDefaultAudioSink = modelData; else Pipewire.preferredDefaultAudioSource = modelData } }
    }
    Component { id: sound; SetPage {
        SetCard { title: T.tr("Playback")
            SetSlide { visible: !!Sound.out; name: T.tr("Playback"); icon: Sound.icon; clickable: true; value: Sound.volume; muted: Sound.muted; onMoved: v => Sound.set(Sound.out, v); onIconClicked: Sound.out.muted = !Sound.out.muted }
            SetLine { visible: outs.count === 0; text: T.tr("No device found") }
            Devices { id: outs; out: true } }
        SetCard { title: T.tr("Microphone")
            SetSlide { visible: !!Sound.mic; name: T.tr("Microphone"); icon: muted ? "microphone-sensitivity-muted" : "microphone-sensitivity-high"; clickable: true; value: Sound.mic?.volume ?? 0; muted: Sound.mic?.muted ?? false; onMoved: v => Sound.set(Sound.mic, v); onIconClicked: Sound.mic.muted = !Sound.mic.muted }
            SetLine { visible: ins.count === 0; text: T.tr("No device found") }
            Devices { id: ins; out: false } } } }

    Component { id: network; SetNetwork {} }
    Component { id: bluetooth; SetBluetooth {} }

    Component { id: input; SetPage {
        id: keys
        property var layouts: []
        property bool all: false      // the list of layouts is open
        Process { running: true; command: ["python3", "-I", SetHypr.helper, "layouts"]; stdout: StdioCollector { onStreamFinished: { try { keys.layouts = JSON.parse(text) } catch (e) { console.warn("layouts:", e) } } } }
        SetCard { title: T.tr("Mouse")
            SetLine { text: T.tr("Speed") }
            SetSlide { name: T.tr("Speed"); icon: "input-mouse-symbolic"; value: (SetHypr.s.speed + 1) / 2; onMoved: v => SetHypr.set("speed", Math.round((v * 2 - 1) * 100) / 100) }
            SetLine { text: T.tr("Acceleration"); sub: T.tr("Turn off for even movement in games"); SetSwitch { name: T.tr("Acceleration"); on: SetHypr.s.accel; onHit: SetHypr.set("accel", !on) } }
            SetLine { text: T.tr("Natural scrolling"); sub: T.tr("Content follows the finger, as on a phone"); SetSwitch { name: T.tr("Natural scrolling"); on: SetHypr.s.natural; onHit: SetHypr.set("natural", !on) } } }
        SetCard { title: T.tr("Touchpad"); visible: SetHypr.s.touchpad
            SetLine { text: T.tr("Natural scrolling"); sub: T.tr("Content follows the finger, as on a phone"); SetSwitch { name: T.tr("Touchpad") + ", " + T.tr("Natural scrolling"); on: SetHypr.s.touchnatural; onHit: SetHypr.set("touchnatural", !on) } } }
        SetCard { title: T.tr("Keyboard")
            SetLine { text: T.tr("Language"); sub: keys.layouts.find(l => l[0] === SetHypr.s.layout)?.[1] ?? SetHypr.s.layout.toUpperCase().split(",").join(", "); SetPill { text: T.tr("Change"); on: keys.all; onHit: { keys.all = !keys.all; if (keys.all) { find.text = ""; find.input.forceActiveFocus(); Qt.callLater(() => { keys.contentY = Math.max(0, keys.contentHeight - keys.height); list.positionViewAtIndex(list.model.findIndex(l => l[0] === SetHypr.s.layout), ListView.Center) }) } } } }
            SetField { id: find; visible: keys.all; Layout.fillWidth: true; icon: "search-symbolic"; hint: T.tr("Search"); input.Keys.onEscapePressed: keys.all = false; onAccepted: if (text && list.count) SetHypr.set("layout", list.model[0][0]) }
            ListView {      // without a search only the main ones, not every variant
                id: list; visible: keys.all; Layout.fillWidth: true; implicitHeight: 230; clip: true; spacing: 4; boundsBehavior: Flickable.StopAtBounds
                model: { const t = root.fold(find.text.trim()); const rank = l => l[0] === t ? 0 : root.fold(l[1]).startsWith(t) ? 1 : 2
                    return t ? keys.layouts.filter(l => root.fold(l[1] + " " + l[0]).includes(t)).sort((a, b) => rank(a) - rank(b)) : keys.layouts.filter(l => !l[0].includes("(") || l[0] === SetHypr.s.layout) }
                delegate: SetRow { required property var modelData; width: ListView.view.width; text: modelData[1]; on: SetHypr.s.layout === modelData[0]; onHit: SetHypr.set("layout", modelData[0]) }
            } } } }

    Component { id: about; SetPage {
        id: facts
        property var list: []
        Process { running: true; command: ["python3", "-I", SetHypr.helper, "info"]; stdout: StdioCollector { onStreamFinished: { try { facts.list = JSON.parse(text).filter(x => x[1]) } catch (e) { console.warn("info:", e) } } } }
        SetCard { visible: facts.list.length > 0; Repeater { model: facts.list; RowLayout { id: fact; required property var modelData; Layout.fillWidth: true
            Text { text: T.tr(fact.modelData[0]); color: Theme.dim; font.pixelSize: 13; Layout.preferredWidth: 130 }
            Text { text: fact.modelData[1]; color: Theme.ink; font.pixelSize: 13; Layout.fillWidth: true; elide: Text.ElideRight; textFormat: Text.PlainText } } } } } }
}
