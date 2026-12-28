pragma Singleton
import QtQuick

// The letters of the clock in the bar: those of the widgets, each in the size and weight that suits one line.
QtObject {
    id: root
    readonly property var all: [["plain", 15, 600], ["pixel", 17, 500], ["dots", 18, 900], ["mono", 14, 600], ["wide", 13, 500], ["tall", 18, 700], ["serif", 19, 400], ["hand", 21, 700], ["grotesk", 16, 700]]
    readonly property var now: all.find(f => f[0] === Prefs.face) ?? all[0]
    readonly property font font: letters(now, 1)
    readonly property font small: letters(now, 14 / 15)
    function letters(f, times) { return Qt.font({ family: Faces.family(f[0]), pixelSize: Math.round(f[1] * times), weight: f[2], variableAxes: Faces.axes(f[0], f[2]), features: { "tnum": 1 } }) }
}
