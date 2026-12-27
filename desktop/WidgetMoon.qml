import QtQuick
import QtQuick.Shapes
import "Sky.js" as Sky
// The moon as it looks today, with a few of its dark plains.
Item {
    id: m
    property real at: 0             // see Sky.moon
    property bool south: false      // there it stands on its head
    property color ink: Theme.ink
    property color back: Theme.base
    readonly property bool bright: Theme.material.light(ink) < .5      // on a bright ground the shadow is dark, and not the light
    readonly property color lit: bright ? Theme.textOn(ink) : ink
    readonly property real r: width / 2
    height: width; rotation: south ? 180 : 0
    Rectangle { anchors.fill: parent; radius: width / 2; color: Qt.alpha(m.ink, m.bright ? .82 : .12) }
    Item {
        id: face; anchors.fill: parent; visible: false; layer { enabled: true; smooth: true }
        Rectangle { anchors.fill: parent; radius: width / 2; color: m.lit }
        Repeater {
            model: [[.35, .28, .14], [.5, .22, .09], [.24, .42, .1], [.3, .55, .08], [.62, .3, .075], [.7, .4, .085], [.66, .52, .05], [.42, .4, .05], [.45, .78, .035], [.6, .72, .022], [.82, .6, .022], [.3, .76, .02]]
            Rectangle { required property var modelData; width: 2 * modelData[2] * m.width; height: width; radius: width / 2; x: modelData[0] * m.width - width / 2; y: modelData[1] * m.width - width / 2; color: Theme.material.mix(m.lit, m.bright ? m.ink : m.back, .14) }
        }
    }
    Shape { anchors.fill: parent; preferredRendererType: Shape.CurveRenderer; ShapePath { strokeWidth: -1; strokeColor: "transparent"; fillItem: face; PathSvg { path: Sky.shape(m.at, m.r) } } }
}
