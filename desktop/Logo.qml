import QtQuick
import QtQuick.Shapes

// Avela's sign as a pane of glass in your colour: thin inside, a bright rim, and now and then a soft light passes over it.
Item {
    id: logo
    property color tone: Theme.accent
    property bool awake: false      // nothing moves before
    property real pace: 1           // how often the light comes
    readonly property bool alive: awake && visible && pace > 0
    readonly property string form: "M55.4 207.5A82 82 0 0 1 46.5 120.6L82.4 48.3A42 42 0 0 1 157.6 48.3L193.5 120.6A82 82 0 0 1 184.6 207.5A19 19 0 0 1 154.7 184.1A44 44 0 0 0 159.4 137.4L123.6 65.2A4 4 0 0 0 116.4 65.2L80.6 137.4A44 44 0 0 0 85.3 184.1A19 19 0 0 1 55.4 207.5zM94 157a26 26 0 1 0 52 0a26 26 0 1 0 -52 0z"
    readonly property color pale: Qt.tint(tone, "#73ffffff")
    implicitWidth: 52; implicitHeight: width
    Behavior on tone { ColorAnimation { duration: 500 } }
    property real pass: -.4      // where the light is on its way from the upper left to the lower right
    function at(d) { return Math.max(.001, Math.min(.999, pass + d)) }
    SequentialAnimation on pass {
        running: logo.alive; loops: Animation.Infinite; alwaysRunToEnd: true
        PauseAnimation { duration: 2400 / Math.max(.2, logo.pace) }
        NumberAnimation { from: -.4; to: 1.4; duration: 1800; easing.type: Easing.InOutSine }
    }
    Shape {
        width: 240; height: 240; scale: logo.width / 240; transformOrigin: Item.TopLeft; preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: Qt.alpha(logo.pale, .9); strokeWidth: Math.max(3, 260 / Math.max(1, logo.width)); joinStyle: ShapePath.RoundJoin
            fillGradient: LinearGradient {
                x1: 46; y1: 26; x2: 194; y2: 214
                GradientStop { position: 0; color: Qt.alpha(logo.pale, .6) }
                GradientStop { position: logo.at(-.22); color: Qt.alpha(Qt.tint(logo.pale, Qt.alpha(logo.tone, logo.at(-.22))), .6 - .2 * logo.at(-.22)) }
                GradientStop { position: logo.at(0); color: Qt.alpha(logo.pale, .85) }
                GradientStop { position: logo.at(.22); color: Qt.alpha(Qt.tint(logo.pale, Qt.alpha(logo.tone, logo.at(.22))), .6 - .2 * logo.at(.22)) }
                GradientStop { position: 1; color: Qt.alpha(logo.tone, .4) }
            }
            PathSvg { path: logo.form }
        }
    }
}
