import QtQuick
import QtQuick.Window
import QtQuick.Particles
import org.kde.layershell as LS
// Quiet snow or rain between the wallpaper and the windows. Never takes input.
Window {
    id: win
    readonly property bool rain: Qt.application.arguments.indexOf("rain") >= 0
    width: Screen.width; height: Screen.height
    visible: true; color: "transparent"; title: "avela-weather"
    flags: Qt.FramelessWindowHint | Qt.WindowTransparentForInput | Qt.WindowDoesNotAcceptFocus
    LS.Window.anchors: LS.Window.AnchorTop | LS.Window.AnchorBottom | LS.Window.AnchorLeft | LS.Window.AnchorRight
    LS.Window.layer: LS.Window.LayerBottom
    LS.Window.scope: "avela-weather"
    LS.Window.exclusionZone: -1
    LS.Window.keyboardInteractivity: LS.Window.KeyboardInteractivityNone
    ParticleSystem { id: sys; running: win.visible }
    ImageParticle { system: sys; groups: ["snow"]; source: "assets/flake.png"; color: "#f4f6f8"; alpha: .5; alphaVariation: .22; entryEffect: ImageParticle.Fade }
    Emitter {
        system: sys; group: "snow"; enabled: !win.rain; x: -60; y: -20; width: win.width + 120; height: 1
        emitRate: 7; lifeSpan: 32000; lifeSpanVariation: 5000; size: 6; sizeVariation: 4
        velocity: PointDirection { x: 5; xVariation: 8; y: 36; yVariation: 10 }
    }
    Wander { system: sys; groups: ["snow"]; anchors.fill: parent; xVariance: 22; pace: 14; affectedParameter: Wander.Velocity }
    ImageParticle { system: sys; groups: ["rain"]; source: "assets/drop.png"; color: "#dfe8ee"; alpha: .17; alphaVariation: .07; rotation: 4; entryEffect: ImageParticle.None; autoRotation: false }
    Emitter {
        system: sys; group: "rain"; enabled: win.rain; x: 0; y: -40; width: win.width + 100; height: 1
        emitRate: 15; lifeSpan: Math.round(win.height / 135 * 1000) + 600; size: 26; sizeVariation: 8
        velocity: PointDirection { x: -9; y: 150; yVariation: 15 }
    }
}
