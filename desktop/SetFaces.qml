import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import "I18n.js" as T

// Pictures for your account: our drawings and those in your own folder, as they are or in the colours of the desktop.
SetCard {
    id: card
    property var d: ({ ours: [], own: [], name: "", tint: false })
    property bool tint: false
    property string asked: ""      // clicked, until the helper has it
    readonly property string now: asked || d.name
    readonly property string folder: Quickshell.env("HOME") + "/.config/avela/faces"
    readonly property var helper: ["python3", "-I", Prefs.folder + "/session/faces.py"]
    icon: "user-identity"; title: T.tr("Ready pictures"); sub: T.tr("Click one to use it")
    function use(name) { if (work.running) return; asked = name; work.exec([...helper, "use", name, tint ? "on" : "off"]) }
    Process { id: list; running: true; command: [...card.helper, "list"]; stdout: StdioCollector { onStreamFinished: { try { card.d = JSON.parse(text); card.tint = card.d.tint } catch (e) { console.warn("faces:", e) } } } }
    Process { id: work; onExited: code => { if (code === 0) Prefs.set("me", String(Date.now())); card.asked = ""; list.running = true } }
    Connections { target: Prefs; function onMeChanged() { if (!work.running) list.running = true } }

    SetLine { text: T.tr("In the colours of the desktop"); sub: T.tr("The picture changes with your main colour"); SetSwitch { name: T.tr("In the colours of the desktop"); on: card.tint; onHit: { card.tint = !on; if (card.d.name) card.use(card.d.name) } } }
    component Some: Flow {
        id: some
        property var of: []
        Layout.fillWidth: true; spacing: 10
        Repeater {
            model: some.of
            Rectangle {
                id: one
                required property var modelData
                readonly property bool on: card.now === modelData[0]
                width: 78; height: 78; radius: 39; color: "transparent"; border { width: on || activeFocus ? 3 : 0; color: activeFocus ? Theme.ink : Theme.accent }
                activeFocusOnTab: true; Accessible.role: Accessible.RadioButton; Accessible.name: T.tr("Picture") + " " + modelData[0].replace("own/", ""); Accessible.checkable: true; Accessible.checked: on; Accessible.focusable: true; Accessible.onPressAction: card.use(modelData[0])
                Keys.onSpacePressed: card.use(modelData[0]); Keys.onReturnPressed: card.use(modelData[0]); Keys.onEnterPressed: card.use(modelData[0])
                ClippingRectangle {
                    anchors { fill: parent; margins: 5 } radius: width / 2; color: Qt.alpha(Theme.ink, .06); scale: over.containsMouse && !one.on ? 1.05 : 1; Behavior on scale { Glide { duration: Theme.quick } }
                    Image { anchors.fill: parent; source: Picture.link(one.modelData[1]); sourceSize: Qt.size(160, 160); fillMode: Image.PreserveAspectCrop; asynchronous: true; mipmap: true
                        layer.enabled: card.tint; layer.effect: MultiEffect { colorization: 1; colorizationColor: Theme.accent; brightness: .08 } }
                }
                MouseArea { id: over; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: card.use(one.modelData[0]) }
            }
        }
    }
    Text { visible: card.d.own.length > 0; text: T.tr("Your own"); color: Theme.dim; font.pixelSize: 13 }
    Some { visible: card.d.own.length > 0; of: card.d.own }
    Text { text: T.tr("Drawings"); color: Theme.dim; font.pixelSize: 13; Layout.topMargin: 4 }
    Some { of: card.d.ours }
    SetLine { text: T.tr("Your own"); sub: T.tr("Pictures you put into this folder show up here."); SetPill { text: T.tr("Open the folder"); onHit: Quickshell.execDetached(["sh", "-c", 'mkdir -p "$1" && exec xdg-open "$1"', "sh", card.folder]) } }
}
