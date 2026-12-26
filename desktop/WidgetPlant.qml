import QtQuick
import QtQuick.Shapes
import "I18n.js" as T

// A plant that grows with the day: a sprout in the morning, in flower in the evening. For every 25 minutes of time in peace it gets one more flower.
Widget {
    id: me
    readonly property date now: Widgets.now
    readonly property real day: sample ? .9 : Math.max(0, Math.min(1, (now.getHours() + now.getMinutes() / 60 - 6) / 13))
    readonly property int more25: sample ? 1 : Math.min(3, Math.floor(Focus.minutes / 25))
    readonly property bool cactus: look === "cactus"
    readonly property bool bright: Theme.material.light(ink) < .5      // it stands on something bright
    readonly property color leaf: bright ? tint : Theme.material.mix(tint, ink, .12)
    readonly property color deep: Theme.material.mix(tint, bright ? ink : back, .38)
    readonly property color petal: bright ? Theme.material.mix(tint, back, .5) : ink
    readonly property color heart: bright ? ink : deep
    readonly property color pot: Theme.material.mix(ink, back, .74)
    readonly property string note: T.tr(day < .15 ? "Just woken up" : day < .5 ? "It is growing" : day < .85 ? "Nearly in flower" : "In flower")
    uses: true
    words: T.tr("Plant") + ": " + note
    function hit() { if (!sample) nod.restart() }
    Item {
        id: pic
        readonly property real k: Math.min(parent.width, parent.height) / 106
        width: 100; height: 100; x: (parent.width - 100) / 2; y: (parent.height - 100) / 2; scale: k
        component Drawn: Shape { id: sh; property string path; property color ink: me.leaf; preferredRendererType: Shape.CurveRenderer; ShapePath { strokeColor: "transparent"; strokeWidth: -1; fillColor: sh.ink; PathSvg { path: sh.path } } }
        component Flower: Item {
            id: fl; property real open: 1; property real size: 1; scale: size * (.25 + .75 * open); visible: open > 0
            Repeater { model: 6; WidgetRound { required property int index; x: -4; y: -12.500; width: 8; height: 12; color: me.petal; transform: Rotation { origin { x: 4; y: 12.500 } angle: index * 60 } } }
            WidgetRound { x: -4; y: -4; width: 8; height: 8; color: me.heart }
        }
        Item {
            id: green; width: 100; height: 100; transform: Rotation { id: lean; origin { x: 50; y: 74 } }
            // the usual one: a bent stem with leaves by turns
            Item {
                visible: !me.cactus; anchors.fill: parent
                readonly property real tall: 10 + 46 * me.day
                Shape { preferredRendererType: Shape.CurveRenderer; ShapePath { strokeColor: me.deep; strokeWidth: 2.800; capStyle: ShapePath.RoundCap; fillColor: "transparent"; PathSvg { path: `M50 76C50 ${76 - green.tall * .4} ${50 - green.tall * .1} ${76 - green.tall * .6} 50 ${76 - green.tall}` } } }
                Repeater { model: 6; Drawn { required property int index; readonly property real at: 9 + index * 7.600; readonly property real grown: Math.max(0, Math.min(1, (green.tall - at + 5) / 12)); visible: grown > 0
                    ink: index % 2 ? me.leaf : me.deep; path: "M0 0C3 -11 13 -15 23 -13C21 -3 11 4 0 0Z"
                    x: 50 - green.tall * .035 * Math.sin(at / green.tall * Math.PI); y: 76 - at; transform: Scale { xScale: (index % 2 ? 1 : -1) * grown * (1.08 - index * .09); yScale: grown * (1.08 - index * .09) } } }
                Flower { x: 50; y: 76 - green.tall; open: Math.max(0, (me.day - .55) / .45) }
                Repeater { model: me.cactus ? 0 : me.more25; Flower { required property int index; x: [30, 71, 33][index]; y: [44, 38, 64][index]; size: .5 } }
            }
            readonly property real tall: 10 + 46 * me.day
            // the cactus: arms come later
            Item {
                visible: me.cactus; anchors.fill: parent
                readonly property real h: 24 + 30 * me.day
                id: spiky
                component Limb: WidgetRound { color: me.leaf }
                Limb { x: 39; width: 22; height: spiky.h + 8; y: 76 - spiky.h }
                Limb { visible: me.day > .3; x: 25; width: 20; height: 8.500; y: 57 } Limb { visible: me.day > .3; x: 25; width: 9; y: 57 + 8.500 - height; height: 8 + 14 * Math.min(1, (me.day - .3) / .5) }
                Limb { visible: me.day > .5; x: 56; width: 20; height: 8.500; y: 50 } Limb { visible: me.day > .5; x: 67; width: 9; y: 50 + 8.500 - height; height: 8 + 13 * Math.min(1, (me.day - .5) / .4) }
                Repeater { model: 3; Rectangle { required property int index; x: 44 + index * 5.300; y: 84 - spiky.h; width: 1.300; height: spiky.h - 12; radius: .6; color: Qt.alpha(me.back, .28) } }
                WidgetRound { x: 45; y: 88 - spiky.h + 6; width: 2.600; height: 3.200; color: me.back } WidgetRound { x: 53; y: 88 - spiky.h + 6; width: 2.600; height: 3.200; color: me.back }
                Shape { preferredRendererType: Shape.CurveRenderer; ShapePath { strokeColor: me.back; strokeWidth: 1.300; capStyle: ShapePath.RoundCap; fillColor: "transparent"; PathSvg { path: `M48.300 ${98.5 - spiky.h}Q50.300 ${100.5 - spiky.h} 52.300 ${98.5 - spiky.h}` } } }
                Flower { x: 50; y: 76 - spiky.h; size: .62; open: Math.max(0, (me.day - .6) / .4) }
                Repeater { model: me.cactus ? Math.min(2, me.more25) : 0; Flower { required property int index; x: [29.5, 71.5][index]; y: [44, 38][index]; size: .4; visible: me.day > .8 } }
            }
        }
        Drawn { ink: me.pot; path: "M32.500 78L67.500 78L64.500 94.500C64.200 96.500 63 97.500 61 97.500L39 97.500C37 97.500 35.800 96.500 35.500 94.500Z" }
        Rectangle { x: 29.500; y: 73.500; width: 41; height: 7.500; radius: 2.500; color: me.pot; antialiasing: true }
        Rectangle { x: 32; y: 81; width: 36; height: 1.600; color: Qt.alpha(me.back, .25) }
        SequentialAnimation { id: nod; NumberAnimation { target: lean; property: "angle"; to: 5; duration: Theme.ms(260); easing.type: Easing.OutSine } NumberAnimation { target: lean; property: "angle"; to: -3; duration: Theme.ms(420); easing.type: Easing.InOutSine } NumberAnimation { target: lean; property: "angle"; to: 0; duration: Theme.ms(360); easing.type: Easing.InOutSine } }
    }
}
