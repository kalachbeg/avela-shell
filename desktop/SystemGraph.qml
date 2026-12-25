import QtQuick
import QtQuick.Shapes

// The last minute as a soft line, the newest value at the right. A second line may share the picture.
Item {
    id: graph
    property var values: []
    property var second: []
    property real most: 100
    property color tint: Theme.accent
    readonly property int count: Math.max(12, Math.min(31, values.length))      // short after opening, then a whole minute
    implicitHeight: 64
    property real step: (width - 6) / (count - 1)
    Behavior on step { enabled: graph.values.length > 12; NumberAnimation { duration: 450; easing.type: Easing.OutCubic } }
    property real slide: 0
    onValuesChanged: if (visible && values.length > 1) move.restart(); else slide = 0
    NumberAnimation { id: move; target: graph; property: "slide"; from: graph.step; to: 0; duration: 450; easing.type: Easing.OutCubic }
    function at(v) { return 5 + (height - 8) * (1 - Math.max(0, Math.min(1, v / most))) }
    // flat at every value, so the line never swings past what was measured
    function line(list, closed) {
        if (list.length < 2 || width <= 0) return ""
        const x = i => width - 6 - (list.length - 1 - i) * step, y = list.map(at)
        let p = closed ? `M${x(0)},${height} L${x(0)},${y[0]}` : `M${x(0)},${y[0]}`
        for (let i = 1; i < list.length; i++) { const m = (x(i - 1) + x(i)) / 2; p += ` C${m},${y[i - 1]} ${m},${y[i]} ${x(i)},${y[i]}` }
        return closed ? p + ` L${x(list.length - 1)},${height} Z` : p
    }
    component Dot: Rectangle {
        property var list
        visible: list.length > 0; width: 6; height: 6; radius: 3
        x: graph.width - 9; y: graph.at(list[list.length - 1] ?? 0) - 3
        Rectangle { anchors.centerIn: parent; width: 12; height: 12; radius: 6; color: parent.color; opacity: .25 }
    }
    Repeater { model: 3; Rectangle { required property int index; width: graph.width; height: 1; y: Math.round(5 + (graph.height - 8) * index / 2); color: Theme.ink; opacity: .06 } }
    Item {
        anchors.fill: parent; clip: true
        Item {
            x: graph.slide; width: parent.width; height: parent.height
            Shape {
                anchors.fill: parent; preferredRendererType: Shape.CurveRenderer
                ShapePath {
                    strokeWidth: -1
                    fillGradient: LinearGradient { x1: 0; y1: 0; x2: 0; y2: graph.height; GradientStop { position: 0; color: Qt.alpha(graph.tint, .42) } GradientStop { position: 1; color: Qt.alpha(graph.tint, .03) } }
                    PathSvg { path: graph.line(graph.values, true) }
                }
                ShapePath { strokeWidth: 1.6; strokeColor: Qt.alpha(Theme.ink, .62); fillColor: "transparent"; capStyle: ShapePath.RoundCap; joinStyle: ShapePath.RoundJoin; PathSvg { path: graph.line(graph.second, false) } }
                ShapePath { strokeWidth: 2; strokeColor: graph.tint; fillColor: "transparent"; capStyle: ShapePath.RoundCap; joinStyle: ShapePath.RoundJoin; PathSvg { path: graph.line(graph.values, false) } }
            }
            Dot { list: graph.second; color: Theme.soft }
            Dot { list: graph.values; color: graph.tint }
        }
    }
}
