pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Colours and sizes, the same as in Avela on Plasma. The colour engine writes both files.
Singleton {
    id: theme
    readonly property string home: Quickshell.env("HOME")
    property bool night: false      // the login screen: light text on a darkened picture, whatever the ground is
    readonly property bool turned: night && bright(ground) > .4      // then the two change places
    readonly property color accent: turned ? Qt.tint(store.accent, Qt.alpha(ground, .45)) : store.accent
    readonly property color ink: turned ? ground : words
    readonly property color base: turned ? words : ground
    readonly property color words: { if (store.shell?.ink) return store.shell.ink; const m = store.parts?.text ? scheme.text().match(/\[Colors:Window\][^\[]*?ForegroundNormal=(\d+),(\d+),(\d+)/) : null; return m ? Qt.rgba(m[1] / 255, m[2] / 255, m[3] / 255, 1) : bright(ground) > .4 ? "#262420" : "#f7f5f1" }
    readonly property bool light: bright(base) > .4      // a light ground, text is dark on it
    function alarm(back) { return bright(back) > .4 ? "#b23a2c" : "#ff8a7a" }
    readonly property color bad: alarm(base)       // something is wrong or full
    readonly property color warn: light ? "#8f5400" : "#ffb86b"
    readonly property bool oneClick: /^\[KDE\]\n(?:(?!\[).*\n)*?SingleClick=true/m.test(scheme.text())      // files open with one click
    readonly property bool glassy: (store.coat ?? "plain") !== "plain"      // the sign is of glass, and the small things that stand beside it
    signal painted()      // new colours are in place, the icons too
    signal chosen()       // someone made a choice, here or in another program
    signal foreign()      // KDE's settings gave the programs another accent than ours
    readonly property color dim: Qt.alpha(ink, material.quiet)
    function textOn(c) { const l = bright(c) + .05; return l / (bright("#1f1a16") + .05) >= (bright("#f7f5f1") + .05) / l ? "#1f1a16" : "#f7f5f1" }      // the one that is easier to read
    readonly property color dark: textOn(solid)      // text on the accent
    function bright(c) { const f = x => x <= .04045 ? x / 12.92 : Math.pow((x + .055) / 1.055, 2.4), q = Qt.color(c); return .2126 * f(q.r) + .7152 * f(q.g) + .0722 * f(q.b) }
    readonly property color fill: glassy ? Qt.alpha(accent, .4) : Qt.darker(accent, 1.12)
    readonly property color solid: glassy ? Qt.tint(base, fill) : fill      // the same where nothing may shine through
    readonly property color picked: Qt.alpha(accent, light ? .2 : .32)      // the ground of what is chosen, strong enough to be the colour itself and not a pale one
    readonly property color shine: !glassy ? "transparent" : light ? Qt.darker(accent, 1.35) : Qt.lighter(accent, 1.2)      // the bright edge of the glass
    readonly property color soft: material.hushed
    // the engine notes what the shell shows at once; the programs get it a moment later through the scheme
    readonly property color ground: { if (store.shell?.base) return store.shell.base; const m = scheme.text().match(/\[Colors:Window\][^\[]*?BackgroundNormal=(\d+),(\d+),(\d+)/); return m && (store.ground === "light" || Math.max(m[1], m[2], m[3]) < 90) ? Qt.rgba(m[1] / 255, m[2] / 255, m[3] / 255, 1) : store.ground === "light" ? "#f0efea" : "#1a1915" }      // a light scheme only when it was chosen here
    readonly property bool black: store.tones === "dark" && store.ground !== "light"      // the mix "Dark": its glass is black, colour only where something is chosen
    readonly property Material material: Material { kind: Prefs.surface; wish: Prefs.clear; rough: Prefs.grain; blurred: !(Game.on && Game.effects); able: Quickshell.env("AVELA_BLUR") !== "0"; base: Prefs.surface === "plain" || theme.black ? theme.base : Qt.tint(theme.base, Qt.alpha(theme.accent, theme.light ? .03 : .05)); ink: theme.ink; soft: Qt.tint(theme.base, Qt.alpha(theme.ink, .69)) }
    readonly property color surface: material.surface      // in front of anything
    function glass(behind) { return material.fill(behind) }      // in front of what is known, see Behind.qml
    readonly property color edge: material.edge      // the line around a surface; the light on it is drawn by Rim.qml
    readonly property real grain: material.grain     // of Grain.qml, 0 for none
    readonly property bool sheer: material.sheer     // whether to ask for blur
    function over(a) { return material.over(a) }     // how solid something is that was drawn with "a"
    readonly property color line: Qt.alpha(ink, .13)
    function deep(c, n) { return Qt.darker(c, light ? 1 + (n - 1) * .12 : n) }      // lies lower than c, as the page of a terminal does
    readonly property int radius: 14
    // movement: KDE's own speed of animations, 0 is off. Durations go through ms(), "glide" is the common curve: a quick start and a long soft end
    readonly property real pace: { const m = scheme.text().match(/^\[KDE\]\n(?:(?!\[).*\n)*?AnimationDurationFactor=([\d.]+)/m); return m && isFinite(m[1]) ? Number(m[1]) : 1 }
    function ms(n) { return Math.round(n * pace) }
    readonly property var glide: [.2, .85, .2, 1, 1, 1]
    readonly property int quick: ms(130)       // colours, a hover, small signs
    readonly property int settle: ms(260)      // something finds its new place or size
    readonly property int come: ms(340)        // a panel opens
    readonly property int go: ms(180)          // and closes
    readonly property int slow: ms(520)        // measured values

    FileView {
        path: home + "/.config/avela-color.json"
        blockLoading: true      // the first picture already wears the colours, nothing starts in another one
        watchChanges: true; printErrors: false
        onFileChanged: reload()
        onLoaded: theme.chosen()
        JsonAdapter { id: store; property string accent: "#9a9a9a"; property string coat: "plain"; property var parts: ({}); property var shell: ({}); property string ground: "dark"; property string tones: "" }
    }
    FileView { path: home + "/.local/state/avela/painted"; watchChanges: true; printErrors: false; onFileChanged: { reload(); fresh.restart() } }
    Timer { id: fresh; interval: 400; onTriggered: painted() }      // KDE's icon loader has heard of it by then
    FileView { id: scheme; onTextChanged: { painted(); const m = text().match(/\[Colors:Selection\][^\[]*?DecorationFocus=(\d+),(\d+),(\d+)/); if (m && !Qt.colorEqual(Qt.rgba(m[1] / 255, m[2] / 255, m[3] / 255, 1), accent)) foreign() } path: home + "/.config/kdeglobals"; blockLoading: true; watchChanges: true; printErrors: false; onFileChanged: reload() }
}
