import QtQuick

// Snow or rain, drawn by the graphics card in one go: fall.vert knows the way of each flake. It has no clock of its own:
// whoever shows it calls step() as often as a new picture is wanted, and between two of them nothing happens at all.
Item {
    id: fall
    property bool rain: false
    property real amount: .5        // 0 to 1, 0 lets the last ones melt away
    property url picture            // what lies behind, so that they can be seen on light places too
    property rect ledge             // the drops land on it: the dock
    property real unit: 1           // smaller in a small picture
    property real bold: 1           // and there easier to see
    property real dense: 1          // and more of them
    readonly property bool gone: amount <= 0 && level <= 0
    property real level: 0          // what there is now
    property bool wet: rain         // changes when the others are gone
    property real time: 100
    property real wind: 0
    property real gust: 0

    // a calm breeze, and now and then a breath of wind
    function step(s) {
        s = Math.min(.1, s); time += s; if (time > 50000) time = 100
        const breath = Math.max(0, Math.sin(time * .071) + Math.sin(time * .0437 + 1) - 1.25) * 60 * Math.sin(time * .0191 + 2)
        gust += (breath - gust) * s * .7; wind += (2.5 * Math.sin(time * .021) + gust) * s
        if (wet !== rain) { level = Math.max(0, level - s); if (!level) wet = rain }
        else level += Math.max(-s / 2, Math.min(s / 3, amount - level))
    }
    function settle() { wet = rain; level = amount }      // there at once, without a beginning

    Image { id: flakes; visible: false; source: "flakes.png"; mipmap: true }
    Image { id: ground; visible: false; source: fall.picture; sourceSize.width: 64; asynchronous: true }
    ShaderEffect {
        id: all; anchors.fill: parent; visible: fall.level > 0 && flakes.status === Image.Ready
        readonly property real count: Math.max(24, Math.min(900, Math.round(fall.dense * width * height / fall.unit / fall.unit / 2073600 * (fall.wet ? 260 : 210))))
        readonly property var flakes: flakes
        readonly property var ground: ground
        readonly property real time: fall.time
        readonly property real wind: fall.wind
        readonly property real lean: .09 + fall.gust * .002
        readonly property real rain: fall.wet ? 1 : 0
        readonly property real level: fall.level
        readonly property real unit: fall.unit
        readonly property real bold: fall.bold
        readonly property size size: Qt.size(width, height)
        readonly property size part: { const w = ground.implicitWidth, h = ground.implicitHeight; if (!w || !h || !width || !height) return Qt.size(1, 1); const k = Math.max(width / w, height / h); return Qt.size(width / w / k, height / h / k) }
        readonly property vector4d ledge: Qt.vector4d(fall.ledge.left, fall.ledge.right, fall.ledge.top, 0)
        mesh: GridMesh { resolution: Qt.size(all.count * 4 - 1, 1) }
        vertexShader: "fall.vert.qsb"; fragmentShader: "fall.frag.qsb"; blending: true
    }
}
