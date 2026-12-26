import QtQuick
import QtQuick.Shapes
// A round or a pill in a small drawing that is made larger: a Rectangle would show its corners there.
Shape {
    id: s
    property color color
    readonly property real r: Math.min(width, height) / 2
    preferredRendererType: Shape.CurveRenderer
    ShapePath { strokeWidth: -1; strokeColor: "transparent"; fillColor: s.color; PathRectangle { width: s.width; height: s.height; radius: s.r } }
}
