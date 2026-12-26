import QtQuick

// A picture as a few spots of colour, one for about 40 points of the screen. It is read once and small, then all of this goes away again.
Loader {
    id: it
    property url source
    property real aspect: 16 / 9      // of what the picture fills
    signal read(var map)
    active: false
    onSourceChanged: Qt.callLater(fresh)
    onAspectChanged: Qt.callLater(fresh)
    function fresh() { active = false; if (source.toString() !== "" && aspect > 0) active = true }
    sourceComponent: Canvas {
        id: board; width: 48; height: Math.max(1, Math.round(48 / it.aspect)); opacity: 0
        Image { id: pic; visible: false; source: it.source; asynchronous: true; cache: false; sourceSize: Qt.size(192, 0); onStatusChanged: if (status === Image.Ready) board.requestPaint(); else if (status === Image.Error) it.active = false }
        onImageLoaded: requestPaint()      // the first time it is drawn the board only begins to load it
        onPaint: {
            if (pic.status !== Image.Ready) return
            const c = getContext("2d"), k = Math.max(width / pic.implicitWidth, height / pic.implicitHeight), w = pic.implicitWidth * k, h = pic.implicitHeight * k
            c.drawImage(pic, (width - w) / 2, (height - h) / 2, w, h)
            const d = c.getImageData(0, 0, width, height).data, spots = []
            if (!d[3]) return
            for (let i = 0; i < d.length; i += 4) spots.push(Qt.rgba(d[i] / 255, d[i + 1] / 255, d[i + 2] / 255, 1))
            // what a strong blur makes of it: every spot with those around it
            const soft = spots.map((_, n) => {
                const x = n % width, y = (n - x) / width; let r = 0, g = 0, b = 0, k = 0
                for (let j = Math.max(0, y - 1); j <= Math.min(height - 1, y + 1); j++) for (let i = Math.max(0, x - 1); i <= Math.min(width - 1, x + 1); i++) { const s = spots[j * width + i]; r += s.r; g += s.g; b += s.b; k++ }
                return Qt.rgba(r / k, g / k, b / k, 1)
            })
            it.read({ wide: width, high: height, spots: spots, soft: soft }); Qt.callLater(() => it.active = false)
        }
    }
}
