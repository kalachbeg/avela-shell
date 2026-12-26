import QtQuick
import QtQuick.Effects

// Frosted glass: the part of "backdrop" that lies behind this item, blurred and tinted, with a fine light edge and a soft shadow.
// The backdrop must not be a parent of the glass.
Item {
    id: glass
    property Item backdrop
    property real radius: Theme.radius
    property color tint: Qt.alpha(Theme.base, .64)
    property real blur: 1
    property bool shadow: true
    property point follow      // the place of a parent that moves: what is behind is looked up again
    default property alias content: inside.data
    readonly property rect area: { x; y; follow; width; height; scale; backdrop?.width; backdrop?.height; return backdrop ? mapToItem(backdrop, 0, 0, width, height) : Qt.rect(0, 0, 0, 0) }

    RectangularShadow { anchors.fill: parent; visible: glass.shadow; radius: glass.radius; blur: 44; offset.y: 12; color: "#52000000" }
    Item {
        anchors.fill: parent
        layer.enabled: true
        layer.effect: MultiEffect { maskEnabled: true; maskSource: shape; maskThresholdMin: .5; maskSpreadAtMin: 1 }
        Item {      // blurred at a quarter of the size: cheap, and softer than the effect gets alone
            width: Math.ceil(parent.width / 4); height: Math.ceil(parent.height / 4); scale: 4; transformOrigin: Item.TopLeft
            ShaderEffectSource { id: behind; anchors.fill: parent; visible: false; sourceItem: Theme.sheer ? glass.backdrop : null; sourceRect: glass.area; textureSize: Qt.size(width, height) }
            MultiEffect { anchors.fill: parent; visible: Theme.sheer && glass.backdrop !== null; source: behind; blurEnabled: true; blur: glass.blur; blurMax: 24; saturation: .12; autoPaddingEnabled: false }
        }
        Rectangle { anchors.fill: parent; color: Qt.alpha(glass.tint, Theme.over(glass.tint.a)) }
    }
    Grain { anchors.fill: parent; radius: glass.radius }
    Rectangle { id: shape; anchors.fill: parent; radius: glass.radius; visible: false; layer.enabled: true }
    Rectangle {     // the edge, a little brighter at the top
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.alpha(Theme.ink, .3) }
            GradientStop { position: .4; color: Theme.line }
            GradientStop { position: 1; color: Qt.alpha(Theme.ink, .09) }
        }
        layer.enabled: true
        layer.effect: MultiEffect { maskEnabled: true; maskSource: ring }
    }
    Rectangle { id: ring; anchors.fill: parent; radius: glass.radius; color: "transparent"; border { width: 1; color: "white" } visible: false; layer.enabled: true }
    Item { id: inside; anchors.fill: parent }
}
