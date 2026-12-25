pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// What is open right now. One popup at a time.
Singleton {
    id: root
    property string popup: ""
    property var screen: null
    function toggle(name, on) { if (popup === name) popup = ""; else { screen = on; popup = name } }
    function close() { popup = "" }
    // for shortcuts: quickshell ipc -p <folder> call ui toggle start
    IpcHandler { target: "ui"; function toggle(name: string): void { root.toggle(name, null) } function current(): string { return root.popup } }
}
