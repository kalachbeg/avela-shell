import QtQuick
import QtQuick.Window
import Quickshell
import Quickshell.Services.UPower
import Quickshell.Wayland

// What hangs from the top bar: a black widow on her thread, or a black mamba. It comes down, looks around, waits and goes up again; a click sends it up at once.
PanelWindow {
    id: win
    required property var below      // TopBar.qml
    required property string kind
    readonly property bool widow: kind === "widow"
    readonly property int k: Animals.large ? 3 : 2
    readonly property int tall: (widow ? 20 : 64) * k
    readonly property int most: widow ? 110 * k : tall      // how far down it comes
    readonly property bool there: !below.away && !Ui.locked && !Windows.filled(screen)
    readonly property bool awake: there && Theme.pace > 0 && PowerProfiles.profile !== PowerProfile.PowerSaver
    screen: below.screen; visible: there
    WlrLayershell.namespace: "dock"; WlrLayershell.layer: WlrLayer.Top; exclusionMode: ExclusionMode.Ignore
    anchors { top: true; left: true }
    margins { top: below.low - 1; left: Math.round(screen.width * (widow ? .2 : .8)) - width / 2 }
    implicitWidth: (widow ? 24 : 40) * k; implicitHeight: most
    color: "transparent"
    mask: Region { item: win.down > win.tall * .3 ? body : null }

    property real down: 0            // the lower end, from the bar
    property real goal: 0
    property int beat: 0
    property int sway: 0
    property bool swaying: false
    function any(a, b) { return a + Math.random() * (b - a) }
    function next() {
        if (!awake) return
        const luck = Math.random()
        if (down > 0 && luck < .25) goal = 0
        else if (widow) goal = tall + any(.1, 1) * (most - tall)
        else if (down < tall) goal = tall
        else { swaying = true; sway = Math.round(any(1, 3)) * 8 }
        if (goal === down && !swaying) wait.restart()
    }
    onAwakeChanged: if (awake) wait.restart()
    Component.onCompleted: { wait.interval = 1500; wait.start() }
    Timer { id: wait; onTriggered: { interval = win.any(4000, 15000); win.next() } }
    PetClock {
        running: win.awake && (win.goal !== win.down || win.swaying)
        onTick: {
            win.beat++
            if (win.goal !== win.down) { const d = win.goal - win.down, s = win.k * (win.fast ? 5 : win.widow ? .9 : 1.4); win.down = Math.abs(d) <= s ? win.goal : win.down + (d < 0 ? -s : s) }
            if (win.widow) body.at = Math.floor(win.beat / 2) % 4
            else if (win.beat % 3 === 0) { body.at = (body.at + 1) % 8; if (win.swaying && --win.sway <= 0) win.swaying = false }
            if (win.goal === win.down && !win.swaying) { win.fast = false; wait.restart() }
        }
    }
    property bool fast: false
    Rectangle { visible: win.widow && win.down > win.tall; x: 12 * win.k - width / 2; width: win.k / 2; height: win.down - win.tall + 3 * win.k; color: "#d8d6e4"; opacity: .75 }
    Item {
        id: body; property int at: 0
        y: Math.round(win.down) - win.tall; width: win.width; height: win.tall; clip: true
        Image { x: -body.at * win.width; width: win.width * (win.widow ? 4 : 8); height: win.tall; source: Animals.sheet(win.kind); sourceSize: Animals.sharp(width, height, Screen.devicePixelRatio) }
        MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: { win.swaying = false; win.fast = true; win.goal = 0; wait.stop() } }
    }
}
