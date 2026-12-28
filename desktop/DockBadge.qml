import QtQuick
import QtQuick.Effects
import Quickshell

// How much waits in a program, in the program's own colour: on white where the sign stands on a colour, and white on the colour where it stands on white.
// What has no colour of its own takes yours.
Item {
    id: badge
    property int count: 0
    property string file: ""      // the drawing below it, "" when it is not one of a pack
    property string pack: Colours.st.style
    width: Math.max(18, number.implicitWidth + 10); height: 18
    ColorQuantizer { id: seen; source: badge.count > 0 && badge.file !== "" && /^(normal|light|dark)$/.test(badge.pack) ? "file://" + badge.file : ""; depth: 3; rescaleSize: 32 }
    // the strongest colour of the drawing, dark enough to read white on it, or it on white
    readonly property color own: {
        let best = null, most = .16
        for (const c of seen.colors) { const v = (Math.max(c.r, c.g, c.b) - Math.min(c.r, c.g, c.b)) * (.4 + .6 * Math.max(c.r, c.g, c.b)); if (v > most) { most = v; best = c } }
        return best ? deep(best) : "transparent"
    }
    readonly property bool coloured: own.a > 0
    readonly property bool pale: pack === "light" || seen.colors.filter(c => Math.min(c.r, c.g, c.b) > .8).length > 3      // the drawing itself is mostly white
    readonly property bool white: coloured && !pale
    function lum(c) { const f = v => v <= .04045 ? v / 12.92 : Math.pow((v + .055) / 1.055, 2.4); return .2126 * f(c.r) + .7152 * f(c.g) + .0722 * f(c.b) }
    function deep(c) { let l = c.hslLightness, d = c; while (lum(d) > .18 && l > .12) { l -= .02; d = Qt.hsla(c.hslHue, Math.min(1, c.hslSaturation * 1.05), l, 1) } return d }
    RectangularShadow { anchors.fill: pill; radius: pill.radius; offset.y: 1; blur: 5; color: Qt.rgba(0, 0, 0, .38) }
    Rectangle { id: pill; anchors.fill: parent; radius: height / 2; color: badge.white ? "#ffffff" : badge.coloured ? badge.own : Theme.accent }
    Text { id: number; anchors.centerIn: parent; text: badge.count > 99 ? "99+" : badge.count; color: badge.white ? badge.own : badge.coloured || badge.lum(Theme.accent) < .2 ? "#ffffff" : "#17141d"; font { pixelSize: 11; weight: Font.Bold; features: ({ "tnum": 1 }) } }
}
