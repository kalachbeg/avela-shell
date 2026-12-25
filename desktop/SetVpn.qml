import QtQuick
import QtQuick.Dialogs
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import "I18n.js" as T

// The VPN connections of NetworkManager. Quickshell does not know them, so nmcli is asked.
SetCard {
    id: card
    property var list: []
    property string asking: ""     // the one that needs a name and password
    property string user: ""
    property string error: ""
    property string wrong: ""      // beside the fields
    readonly property var help: SetHelp.vpn
    readonly property var kinds: ({ wireguard: "WireGuard", openvpn: "OpenVPN" })
    readonly property var job: [help.now, ...help.queue].find(q => q && /^(up|down|remove)$/.test(q[0][0]))?.[0] ?? []      // what is being done, and to which
    function act(args, secret) { error = ""; wrong = ""; help.run(args, secret) }
    icon: "preferences-system-network-vpn"; title: "VPN"; sub: T.tr("A protected way into another network")
    corner: SetPill { text: T.tr("Import a file"); usable: !card.help.working; onHit: pick.open() }
    Component.onCompleted: help.run(["list"])
    Connections {
        target: card.help
        function onSaid(args, d) {
            if (d.list) card.list = d.list
            if (d.ask) { card.user = d.user; card.asking = d.ask; card.wrong = d.error } else if (d.error) card.error = d.error; else if (args[0] === "up") card.asking = ""
        }
    }
    Process { running: true; command: ["nmcli", "monitor"]; stdout: SplitParser { onRead: soon.restart() } }      // something changed elsewhere
    Timer { id: soon; interval: 400; onTriggered: card.help.run(["list"]) }
    FileDialog { id: pick; title: T.tr("Choose the file of the VPN"); nameFilters: ["VPN (*.conf *.ovpn)"]; onAccepted: card.act(["import", decodeURIComponent(selectedFile.toString().replace("file://", ""))]) }

    SetNote { text: T.tr(card.error) }
    Text { visible: !card.list.length && !card.error; Layout.fillWidth: true; wrapMode: Text.Wrap; text: T.tr("No VPN yet. Your workplace or VPN provider gives you a file ending in .conf or .ovpn. Import it here."); color: Theme.dim; font.pixelSize: 13 }
    Repeater {
        model: ScriptModel { values: card.list.map(v => v.id) }
        ColumnLayout {
            id: one
            required property string modelData
            property var v: ({ name: "", kind: "", state: "off" })
            readonly property var fresh: card.list.find(v => v.id === modelData)
            onFreshChanged: if (fresh) v = fresh
            readonly property string doing: card.job[1] === modelData ? card.job[0] : ""
            readonly property bool on: doing === "up" || v.state !== "off" && doing !== "down"
            readonly property bool asked: card.asking === modelData
            function send() { if (!secret.text) { secret.input.forceActiveFocus(); return } card.act(["up", modelData, "asked"], name.text.replace(/\n/g, "") + "\n" + secret.text.replace(/\n/g, "") + "\n"); secret.text = "" }
            onAskedChanged: { secret.text = ""; if (asked) { name.text = card.user; (card.user ? secret : name).input.forceActiveFocus() } }
            Layout.fillWidth: true; spacing: 8
            RowLayout {
                spacing: 12
                SetFace { icon: "preferences-system-network-vpn"; lively: one.v.state === "on" }
                SetLine {
                    text: one.v.name; sub: (card.kinds[one.v.kind] ?? "VPN") + " · " + (one.doing === "up" || one.v.state === "wait" ? T.tr("Connecting") : one.on ? T.tr("Connected") : one.asked ? T.tr("Needs a password") : T.tr("Off"))
                    SetSure { visible: !one.on; usable: !card.help.working; Accessible.name: text + ": " + one.v.name; onDone: card.act(["remove", one.modelData]) }
                    SetSwitch { name: "VPN: " + one.v.name; usable: !card.help.working; on: one.on; onHit: { if (one.asked) card.asking = ""; card.act([on ? "down" : "up", one.modelData]) } }
                }
            }
            GridLayout {
                visible: one.asked; Layout.fillWidth: true; Layout.leftMargin: 56; columns: card.width < 560 ? 1 : 3; columnSpacing: 8; rowSpacing: 8
                SetField { id: name; Layout.fillWidth: true; hint: T.tr("User name"); onAccepted: secret.input.forceActiveFocus(); input.Keys.onEscapePressed: card.asking = "" }
                SetField { id: secret; Layout.fillWidth: true; hint: T.tr("Password"); input.echoMode: TextInput.Password; input.inputMethodHints: Qt.ImhSensitiveData; onAccepted: one.send(); input.Keys.onEscapePressed: card.asking = "" }
                SetPill { text: T.tr("Connect"); usable: !card.help.working && secret.text !== ""; onHit: one.send() }
            }
            SetNote { visible: one.asked && text !== ""; Layout.leftMargin: 56; text: T.tr(card.wrong) }
        }
    }
}
