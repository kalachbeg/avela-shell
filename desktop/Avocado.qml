import QtQuick
import QtQuick.Shapes

// The avocado of the drawn icons, in the same pen. "ripe" goes from 0, hard and pale, to 1.
Item {
    id: avo
    property real ripe: 1
    property bool sleeping: ripe < .97
    property bool face: width > 22
    readonly property real line: Math.max(4.6, 150 / Math.max(1, width))      // as thick as on the icons
    readonly property string body: "M50 17C54.2 17 56.5 24.3 59.5 29.5 64 37.3 72 47 72 58 72 70 63.5 78 50 78C36.5 78 28 70 28 58 28 47 36 37.3 40.5 29.5 43.5 24.3 45.8 17 50 17z"
    function mix(a, b, c) { const t = ripe * 2, x = Qt.color(t < 1 ? a : b), y = Qt.color(t < 1 ? b : c), k = t < 1 ? t : t - 1; return Qt.rgba(x.r + (y.r - x.r) * k, x.g + (y.g - x.g) * k, x.b + (y.b - x.b) * k, 1) }
    implicitWidth: 40; implicitHeight: width
    component Coat: ShapePath { joinStyle: ShapePath.RoundJoin; strokeColor: fillColor; PathSvg { path: avo.body } }
    component Round: Rectangle { property real cx; property real cy; property real r; x: cx - r; y: cy - r; width: 2 * r; height: 2 * r; radius: r }
    Item {
        width: 100; height: 100; scale: avo.width / 100; transformOrigin: Item.TopLeft
        Repeater { model: [39.5, 60.5]; Rectangle { required property real modelData; x: modelData - 8; y: 83; width: 16; height: 11; radius: 5.5; color: skin.fillColor; border { width: avo.line * .55; color: "#2d2a1b" } } }
        Shape {
            anchors.fill: parent; preferredRendererType: Shape.CurveRenderer
            Coat { fillColor: "#2d2a1b"; strokeWidth: 20 + avo.line }
            Coat { id: skin; fillColor: avo.mix("#8fae52", "#5f8a2e", "#48402a"); strokeWidth: 20 }
            Coat { fillColor: avo.mix("#aac968", "#739a36", "#5d5433"); strokeWidth: 14 }
            Coat { fillColor: avo.mix("#dfe6b4", "#e6e08a", "#f0e07a"); strokeColor: avo.mix("#c5d694", "#c8d166", "#bccb55"); strokeWidth: 8 }
        }
        Round { cx: 50; cy: 61; r: 12.5; color: "#96603a"; border { width: avo.line * .4; color: "#2d2a1b" } }
        Round { cx: 46; cy: 56.5; r: 3; color: "#bd8a58" }
        Shape {
            visible: avo.face; anchors.fill: parent; preferredRendererType: Shape.CurveRenderer
            ShapePath { strokeColor: avo.sleeping ? "#4b351c" : "transparent"; strokeWidth: Math.max(2, avo.line * .5); fillColor: "transparent"; capStyle: ShapePath.RoundCap; PathSvg { path: "M39.4 38.9q2.9 3.1 5.8 0M54.8 38.9q2.9 3.1 5.8 0" } }
            ShapePath { strokeColor: "#4b351c"; strokeWidth: Math.max(1.8, avo.line * .45); fillColor: "transparent"; capStyle: ShapePath.RoundCap; PathSvg { path: "M48 42.6q2 1.9 4 0" } }
        }
        Repeater { model: avo.face && !avo.sleeping ? [42.3, 57.7] : []; Round { required property real modelData; cx: modelData; cy: 39.2; r: 2.8; color: "#4b351c" } }
        Repeater { model: avo.face ? [37, 63] : []; Rectangle { required property real modelData; x: modelData - 3.4; y: 42; width: 6.8; height: 4.6; radius: 2.3; color: "#e8956f"; opacity: .2 + .45 * avo.ripe } }
    }
}
