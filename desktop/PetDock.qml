import QtQuick
import Quickshell
import Quickshell.Services.UPower
import Quickshell.Wayland

// The animals on the dock, in a window that is only as large as their ground. The pointer reaches them and their toys, everything beside them goes to what is below.
PanelWindow {
    id: win
    required property var below      // Dock.qml
    readonly property int k: Animals.large && Animals.dock.length * 34 * 3 <= implicitWidth - 8 ? 3 : 2      // on a short dock many of them stay small
    screen: below.screen
    WlrLayershell.namespace: "dock"
    WlrLayershell.layer: WlrLayer.Top
    exclusionMode: ExclusionMode.Ignore
    anchors.bottom: true
    margins.bottom: 60 - k
    implicitWidth: 60 * below.count + 20; implicitHeight: 34 * k      // with room for a hop and a heart
    color: "transparent"
    readonly property bool there: !below.away
    visible: there || yard.opacity > 0
    component Spot: Region { property int i; property string part: "body"; item: win.there && !Windows.filled(win.screen) ? yard.touch(i, part) : null }
    mask: Region { regions: [Spot { i: 0 }, Spot { i: 1 }, Spot { i: 2 }, Spot { i: 3 }, Spot { i: 4 }, Spot { i: 0; part: "toy" }, Spot { i: 1; part: "toy" }, Spot { i: 2; part: "toy" }, Spot { i: 3; part: "toy" }, Spot { i: 4; part: "toy" }] }
    PetYard {
        id: yard; anchors.fill: parent; names: Animals.dock; k: win.k; gaps: [[4, width - 4]]
        awake: win.there && !Ui.locked && Theme.pace > 0 && PowerProfiles.profile !== PowerProfile.PowerSaver
        opacity: win.there ? 1 : 0; Behavior on opacity { NumberAnimation { duration: Theme.ms(180) } }
    }
}
