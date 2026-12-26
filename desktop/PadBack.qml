import QtQuick
import QtQuick.Effects
import Quickshell

// The wallpaper, blurred at a low resolution, stretched and softly darkened, a bright one more. On a light ground it is made lighter, a dark one more, until dark text can be read on it.
Item {
    id: back
    readonly property color tint: mean.colors[0] ?? "#666666"
    readonly property real light: .2126 * tint.r + .7152 * tint.g + .0722 * tint.b
    Rectangle { anchors.fill: parent; color: Theme.base }
    Item {
        visible: Theme.sheer
        readonly property real k: Math.max(1, back.height / 300)
        width: Math.ceil(back.width / k); height: Math.ceil(back.height / k); scale: k; transformOrigin: Item.TopLeft
        Image { id: pic; property url missing; anchors.fill: parent; visible: false; source: Picture.source === missing ? Picture.own : Picture.source; asynchronous: true; retainWhileLoading: true; fillMode: Image.PreserveAspectCrop; sourceSize: Qt.size(0, 600); mipmap: true; onStatusChanged: { if (status === Image.Error && source !== Picture.own) missing = source } }
        MultiEffect { anchors.fill: parent; source: pic; blurEnabled: true; blur: 1; blurMax: 32; saturation: .3; autoPaddingEnabled: false }
    }
    Rectangle {
        id: veil; anchors.fill: parent; visible: Theme.sheer
        readonly property real a: Theme.light ? .82 - .2 * back.light : .34 + .4 * back.light
        gradient: Gradient { GradientStop { position: 0; color: Qt.alpha(Theme.base, veil.a + .1) } GradientStop { position: .45; color: Qt.alpha(Theme.base, veil.a) } GradientStop { position: 1; color: Qt.alpha(Theme.base, veil.a + .14) } }
    }
    Grain { anchors.fill: parent }
    ColorQuantizer { id: mean; source: pic.source; depth: 0; rescaleSize: 16 }
}
