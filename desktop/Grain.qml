import QtQuick
import QtQuick.Shapes

// The grain of noisy glass: one small tile, laid out by the graphics card, drawn only when something around it changes. Nothing at all for the other kinds.
// "radius" rounds the corners, "path" (as in an SVG) gives any other shape. "place" is where this item is on the screen, so that the grain
// runs on without a seam from one window into the next.
Loader {
    id: it
    property real radius: 0
    property string path: ""
    property point place: Qt.point(0, 0)
    property real strength: Theme.grain
    active: strength > 0
    sourceComponent: Shape {
        id: shape; opacity: it.strength
        readonly property real dpr: Screen.devicePixelRatio
        Image { id: tile; visible: false; source: "assets/grain-fine.png"; smooth: false; layer { enabled: true; smooth: false; textureSize: Qt.size(128, 128); wrapMode: ShaderEffectSource.Repeat } }
        ShapePath {
            strokeWidth: -1; strokeColor: "transparent"; fillItem: tile
            fillTransform: PlanarTransform.fromAffineMatrix(1 / shape.dpr, 0, 0, 1 / shape.dpr, -it.place.x, -it.place.y)
            PathRectangle { width: it.path ? 0 : shape.width; height: it.path ? 0 : shape.height; radius: Math.min(it.radius, width / 2, height / 2) }
            PathSvg { path: it.path }
        }
    }
}
