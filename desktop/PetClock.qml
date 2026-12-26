import QtQuick

// Listens to the clock of the animals while it is wanted.
QtObject {
    id: ear
    property bool running: false
    signal tick()
    property bool heard: false
    function tell(on) { if (on !== heard) { heard = on; Animals.ears += on ? 1 : -1 } }
    onRunningChanged: tell(running)
    Component.onCompleted: tell(running)
    Component.onDestruction: tell(false)
    property Connections link: Connections { target: Animals; enabled: ear.heard; function onTick() { ear.tick() } }
}
