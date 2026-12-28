import QtQuick

// The weather in dots, for a bar whose letters are dots or pixels: a picture in colour beside them looked like a stranger.
Canvas {
    id: dots
    property int code: 0
    property bool day: true
    property bool square: false      // pixels instead of round dots
    property color ink: Theme.ink
    readonly property int step: 2
    // # full, + softer: drops, flakes, and what stands behind the cloud
    readonly property var cloud: ["    ####   ", "  ##    #  ", " #       # ", "#         #", " ######### "]
    readonly property var rows: code === 0 ? day ? ["     #     ", "  #     #  ", "    ###    ", "   #   #   ", "#  #   #  #", "   #   #   ", "    ###    ", "  #     #  ", "     #     "]
                                                 : ["    ###    ", "   ###     ", "  ###      ", "  ###      ", "  ####   # ", "   ####### ", "    #####  "]
        : code <= 2 ? [...(day ? ["       +   ", "    +    + ", "      ++   "] : ["      ++   ", "     ++    ", "     +++ + "]), "   ### ++  ", "  #   ##   ", " #      #  ", "#        # ", " ########  "]
        : code === 3 ? ["    ####   ", "  ##    #  ", " #       # ", "#         #", "#         #", " ######### "]
        : code <= 48 ? [" ######### ", "", "###########", "", "  +++++++++", "", " +++++++   "]
        : code <= 55 ? [...cloud, "", "  +  +  +  "]
        : code >= 71 && code <= 77 || code === 85 || code === 86 ? [...cloud, "", " +   +   + ", "   +   +   ", " +   +   + "]
        : code >= 95 ? [...cloud, "     ++    ", "    ++     ", "     ++    ", "    +      "]
        : [...cloud, "", "   +  +  + ", "  +  +  +  ", " +  +  +   "]
    implicitWidth: 11 * step; implicitHeight: rows.length * step
    onRowsChanged: requestPaint(); onInkChanged: requestPaint(); onSquareChanged: requestPaint(); onHeightChanged: requestPaint()
    onPaint: {
        const c = getContext("2d"); c.reset(); c.fillStyle = ink
        rows.forEach((r, y) => { for (let x = 0; x < r.length; x++) if (r[x] !== " ") {
            c.globalAlpha = r[x] === "#" ? 1 : .7
            if (square) c.fillRect(x * step, y * step, step, step); else { c.beginPath(); c.arc((x + .5) * step, (y + .5) * step, step * .44, 0, 2 * Math.PI); c.fill() }
        } })
    }
}
