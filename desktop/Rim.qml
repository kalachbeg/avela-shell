import QtQuick
import QtQuick.Window

// The edge of a pane: light from above on it, a quiet line around it, a soft shadow outside. One call to the graphics card, only when the pane is drawn anew.
// It lies in the pane (a Rectangle) and follows its size and corners. "gapFrom" to "gapTo": the lower edge is open there, see Edge.qml.
ShaderEffect {
    id: it
    property Item pane: parent
    property var material: Theme.material
    property real gapFrom: 0
    property real gapTo: 0
    property bool hangs: false      // the opening is in the upper edge, no line, and no shadow up there
    property real room: 34      // for the shadow; not more than the window has around the pane
    readonly property real dpr: Screen.devicePixelRatio
    readonly property real pad: shade > 0 ? room : 1
    property real rim: material.rim
    property real rind: material.rind
    property real shade: material.shade
    readonly property real below: hangs ? 1 : 0
    readonly property size size: Qt.size(width, height)
    readonly property point gap: Qt.point(gapFrom, gapTo)
    readonly property vector4d bend: { const m = Math.min(pane.width, pane.height) / 2, r = v => Math.min(m, v ?? 0); return Qt.vector4d(r(pane.topLeftRadius), r(pane.topRightRadius), r(pane.bottomRightRadius), r(pane.bottomLeftRadius)) }
    property color edge: hangs ? "transparent" : material.edge
    readonly property color gleam: material.gleam
    readonly property color gloom: material.gloom
    x: -pad; y: -pad; width: pane.width + 2 * pad; height: pane.height + 2 * pad
    fragmentShader: "shaders/rim.frag.qsb"
}
