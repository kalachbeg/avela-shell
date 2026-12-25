import QtQuick
import QtQuick.Shapes

// The mascot, with what the mood adds: closed eyes, an umbrella, notes, a moon. Everything is placed in the pixels of her picture (1024 wide),
// "view" is the part of it that is shown. The parent cuts off what sticks out.
Item {
    id: fig
    property string mood: "calm"
    property bool awake: false      // pictures are read the first time they are needed, and nothing moves before
    property bool whole: false      // the whole picture instead of the face
    property bool around: true      // draw what the mood adds
    readonly property bool alive: awake && visible && !Mascot.still
    readonly property string shown: Mascot.picture(mood)
    readonly property bool own: shown === mood && mood !== "calm"      // a picture made for this mood
    readonly property bool wet: around && (mood === "rain" || mood === "snow")
    readonly property bool dream: mood === "asleep"
    readonly property bool closed: !own && (dream || mood === "happy")
    // the face and the avocado beside it; with the umbrella the view steps back
    readonly property var view: whole ? [0, 0, 1024] : own ? [120, 30, 740] : wet ? [20, -170, 980] : ({ busy: [150, 0, 790], hot: [60, 20, 880] })[mood] ?? [120, 30, 740]
    property real fromX: view[0]
    property real fromY: view[1]
    property real span: view[2]
    Behavior on fromX { enabled: fig.alive; NumberAnimation { duration: 700; easing.type: Easing.InOutSine } }
    Behavior on fromY { enabled: fig.alive; NumberAnimation { duration: 700; easing.type: Easing.InOutSine } }
    Behavior on span { enabled: fig.alive; NumberAnimation { duration: 700; easing.type: Easing.InOutSine } }
    readonly property real mark: whole ? .62 : span / 740      // drawn signs keep their size on the screen
    property bool counted: false
    function count() { const on = awake && visible; if (on !== counted) { counted = on; Mascot.eyes += on ? 1 : -1 } }
    onAwakeChanged: count()
    onVisibleChanged: count()
    Component.onCompleted: count()
    Component.onDestruction: if (counted) Mascot.eyes--

    property real breath: 0
    SequentialAnimation on breath { running: fig.alive; loops: Animation.Infinite; NumberAnimation { to: 1; duration: 2100; easing.type: Easing.InOutSine } NumberAnimation { to: 0; duration: 2500; easing.type: Easing.InOutSine } }
    property real sway: 0
    SequentialAnimation on sway { running: fig.alive && fig.mood === "happy"; loops: Animation.Infinite; alwaysRunToEnd: true; NumberAnimation { to: 1; duration: 700; easing.type: Easing.OutSine } NumberAnimation { to: -1; duration: 1400; easing.type: Easing.InOutSine } NumberAnimation { to: 0; duration: 700; easing.type: Easing.InSine } }
    property real beat: .35      // goes round for everything that floats or falls; the still picture stands here
    NumberAnimation on beat { running: fig.alive && (fig.wet || fig.closed); from: .35; to: 1.35; duration: fig.mood === "rain" ? 2600 : fig.mood === "snow" ? 9000 : 6400; loops: Animation.Infinite }

    component Soft: Item { property bool on; opacity: on ? 1 : 0; visible: opacity > 0; Behavior on opacity { NumberAnimation { duration: 700; easing.type: Easing.InOutSine } } }
    // a "z" or a note on its way up
    component Floating: Shape {
        property real phase; property string form; property var from; property var to; property real size: 1
        readonly property real t: (fig.beat + phase) % 1
        x: from[0] + (to[0] - from[0]) * t + Math.sin(t * 9 + phase * 7) * 12 * fig.mark; y: from[1] + (to[1] - from[1]) * t
        opacity: Math.min(1, t * 5, (1 - t) * 3.2); scale: fig.mark * size * (.7 + .4 * t); rotation: Math.sin(t * 6 + phase * 5) * 9
        preferredRendererType: Shape.CurveRenderer
        ShapePath { strokeColor: "#3b2f20"; strokeWidth: 27; fillColor: "transparent"; capStyle: ShapePath.RoundCap; joinStyle: ShapePath.RoundJoin; PathSvg { path: form } }
        ShapePath { strokeColor: "#fdf6df"; strokeWidth: 14; fillColor: "transparent"; capStyle: ShapePath.RoundCap; joinStyle: ShapePath.RoundJoin; PathSvg { path: form } }
    }

    // rain or snow: most of it behind her, a little in front
    component Falling: Soft {
        id: fall; property alias model: drops.model; property bool front: false
        on: fig.wet; anchors.fill: parent
        Repeater {
            id: drops
            Rectangle {
                required property int index
                readonly property bool snow: fig.mood === "snow"
                readonly property int n: index + (fall.front ? 40 : 0)
                readonly property real t: (fig.beat * (1 + n % 2) + n * .381) % 1
                width: snow ? 18 + n * 5 % 12 : 8; height: snow ? width : 74 + n * 13 % 40; radius: width / 2; rotation: snow ? 0 : 7
                x: 30 + n * 61 % 97 * 10 + (snow ? Math.sin(t * 7 + n) * 26 : -70 * t); y: -260 + t * 1180; color: snow ? "#f8fafb" : "#d5e6ec"; opacity: (snow ? .9 : .7) * (fall.front ? .6 : 1)
            }
        }
    }

    Item {
        id: stage; width: 1024; height: 1024; transformOrigin: Item.TopLeft; scale: fig.width / fig.span; x: -fig.fromX * scale; y: -fig.fromY * scale

        Soft {      // the moon and some stars behind her
            on: fig.around && Mascot.lively && Mascot.night && !fig.wet && !fig.whole; x: fig.fromX; y: fig.fromY; width: fig.span; height: fig.span
            Rectangle { anchors.fill: parent; color: "#1c2644"; opacity: .55 }
            Shape { x: parent.width * .13; y: parent.height * .2; scale: fig.mark; preferredRendererType: Shape.CurveRenderer
                ShapePath { fillColor: "#f4e6b4"; strokeColor: "#3b2f20"; strokeWidth: 6; joinStyle: ShapePath.RoundJoin; PathSvg { path: "M40 0A46 46 0 1 0 74 74A40 40 0 1 1 40 0z" } } }
            Repeater { model: [[.3, .13, 9], [.12, .47, 7], [.86, .2, 9], [.76, .09, 6]]; Rectangle { required property var modelData; x: parent.width * modelData[0]; y: parent.height * modelData[1]; width: modelData[2] * fig.mark; height: width; radius: width / 2; color: "#f4e6b4"; opacity: .8 } }
        }
        Falling { model: 26 }

        Item {
            id: body; anchors.fill: parent
            transform: [Scale { origin.x: 512; origin.y: 1024; yScale: 1 + .011 * fig.breath; xScale: 1 + .004 * fig.breath }, Rotation { origin.x: 512; origin.y: 1100; angle: fig.sway * 1.3 }]
            Soft { on: fig.wet && !fig.own; x: 40; y: -170; width: 960; height: 541
                Image { anchors.fill: parent; source: fig.awake && fig.wet && !fig.own || parent.visible ? Mascot.link("umbrella.svg") : ""; sourceSize: fig.width > 200 ? Qt.size(960, 541) : Qt.size(360, 203); asynchronous: true; mipmap: true } }
            Repeater {
                model: ["calm", "busy", "hot", "asleep", "happy", "rain", "snow", "low"].filter(m => Mascot.picture(m) === m)
                Image {
                    id: pic
                    required property string modelData
                    readonly property bool on: fig.shown === modelData
                    property bool used: on && fig.awake
                    onOnChanged: if (on && fig.awake) used = true
                    Connections { target: fig; function onAwakeChanged() { if (fig.awake && pic.on) pic.used = true } }
                    anchors.fill: parent; asynchronous: true; mipmap: true; sourceSize: fig.width > 200 ? Qt.size(1024, 1024) : Qt.size(420, 420)
                    source: used ? Mascot.link(modelData + ".png") : ""
                    opacity: on ? 1 : 0; visible: opacity > 0
                    Behavior on opacity { NumberAnimation { duration: 700; easing.type: Easing.InOutSine } }
                    // her eyelids, where a picture of them lies beside this one; they are made for this place
                    Image {
                        id: lids; readonly property bool there: Mascot.has(pic.modelData + "-lids")
                        x: 270; y: 300; width: 360; height: 260; asynchronous: true; mipmap: true; source: pic.used && there ? Mascot.link(pic.modelData + "-lids.png") : ""
                        opacity: fig.closed ? 1 : 0; visible: opacity > 0
                        Behavior on opacity { enabled: !blink.running; NumberAnimation { duration: 420; easing.type: Easing.InOutSine } }
                        SequentialAnimation { id: blink; NumberAnimation { target: lids; property: "opacity"; to: 1; duration: 60 } PauseAnimation { duration: 80 } NumberAnimation { target: lids; property: "opacity"; to: 0; duration: 110 } onFinished: lids.opacity = Qt.binding(() => fig.closed ? 1 : 0) }
                        Timer { running: fig.alive && pic.on && lids.there && !fig.closed; repeat: true; interval: 4200; onTriggered: { interval = 2600 + Math.random() * 4600; blink.restart() } }
                    }
                }
            }
        }

        Falling { model: 6; front: true }
        Rectangle { x: fig.fromX; y: fig.fromY; width: fig.span; height: fig.span; visible: opacity > 0; color: "#141c3c"; opacity: fig.around && fig.dream && Mascot.night && !fig.whole ? .3 : 0; Behavior on opacity { NumberAnimation { duration: 700 } } }
        Rectangle {      // morning and evening sun from the upper left
            readonly property bool low: Mascot.lively && (Mascot.hour >= 6 && Mascot.hour < 10 || Mascot.hour >= 18 && Mascot.hour < 21)
            x: fig.fromX; y: fig.fromY; width: fig.span; height: fig.span; visible: opacity > 0; opacity: fig.around && low && fig.mood === "calm" && !fig.whole ? 1 : 0
            gradient: Gradient { GradientStop { position: 0; color: Mascot.hour < 12 ? "#48ffdf9a" : "#48ffb070" } GradientStop { position: .75; color: "transparent" } }
        }
        Soft {
            on: fig.around && fig.dream; anchors.fill: parent      // the avocado sleeps too
            Repeater { model: 2; Floating { required property int index; phase: index / 2; form: "M-24 -26H24L-24 26H24"; from: [690, 400]; to: [560, 90]; size: 1.25 } }
        }
        Soft {
            on: fig.around && fig.mood === "happy"; anchors.fill: parent
            Repeater { model: [[230, 640, 175, 130], [800, 380, 720, 60], [190, 560, 290, 60]]; Floating { required property int index; required property var modelData; phase: index / 3; form: "M-12 30V-26l40-10v48M-12 31a12 9 0 1 1-.1-1M28 13a12 9 0 1 1-.1-1"; from: [modelData[0], modelData[1]]; to: [modelData[2], modelData[3]]; size: 1.15 } }
        }
    }
}
