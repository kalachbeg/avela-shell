import QtQuick
import QtQuick.Shapes

// Avela's sign as a pane of glass in your colour: thin inside, a bright rim, and now and then a soft light passes over it.
Item {
    id: logo
    property color tone: Theme.accent
    property bool awake: false      // nothing moves before
    property real pace: 1           // how often the light comes
    readonly property bool alive: awake && visible && pace > 0
    readonly property string form: "M129.34 28.91L215.74 175.35A9.23 9.23 0 0 1 207.30 189.26A111.51 111.51 0 0 1 112.74 29.61A9.42 9.42 0 0 1 129.34 28.91zM87.16 68.64A124.27 124.27 0 0 0 101.24 138.87A79.68 79.68 0 0 1 31.31 188.23A8.18 8.18 0 0 1 23.87 175.91zM112.70 145.50A39.17 39.17 0 0 0 151.87 184.66A39.17 39.17 0 0 0 112.70 223.83A39.17 39.17 0 0 0 73.53 184.66A39.17 39.17 0 0 0 112.70 145.50z"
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
