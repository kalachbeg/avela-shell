import QtQuick
import QtQuick.Shapes
// A soft line through points, with a light fall of colour below it. It never swings past its points.
Item {
    id: it
    property var points: []
    property color ink: Theme.accent
    property real thick: 3
    property real fall: .26        // how strong the area below is
    readonly property string line: {
        const p = points; if (p.length < 2) return ""
        const s = p.slice(1).map((b, i) => (b.y - p[i].y) / Math.max(.01, b.x - p[i].x)), m = [s[0], ...s.slice(1).map((b, i) => s[i] * b <= 0 ? 0 : 2 * s[i] * b / (s[i] + b)), s[s.length - 1]], n = v => v.toFixed(1)
        return "M" + n(p[0].x) + " " + n(p[0].y) + p.slice(1).map((b, i) => { const a = p[i], h = (b.x - a.x) / 3; return "C" + [a.x + h, a.y + m[i] * h, b.x - h, b.y - m[i + 1] * h, b.x, b.y].map(n).join(" ") }).join("")
    }
    Shape {
        anchors.fill: parent; visible: it.line !== ""; preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeWidth: -1; strokeColor: "transparent"
            fillGradient: LinearGradient { x1: 0; x2: 0; y1: 0; y2: it.height; GradientStop { position: 0; color: Qt.alpha(it.ink, it.fall) } GradientStop { position: 1; color: Qt.alpha(it.ink, 0) } }
            PathSvg { path: it.line ? it.line + "L" + it.points[it.points.length - 1].x.toFixed(1) + " " + it.height + "L" + it.points[0].x.toFixed(1) + " " + it.height + "Z" : "" }
        }
        ShapePath { strokeWidth: it.thick; strokeColor: it.ink; fillColor: "transparent"; capStyle: ShapePath.RoundCap; joinStyle: ShapePath.RoundJoin; PathSvg { path: it.line } }
    }
}
