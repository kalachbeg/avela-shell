import QtQuick
import QtQuick.Layouts
import "I18n.js" as T

// Mouse, keyboard, headset ... and how full they are; whether the bar shows it; and the part that asks USB receivers, which belongs to the administrator.
SetCard {
    id: card
    property string part: ""         // in place: no, yes, old
    property var hidden: []          // the devices here that only this part can ask
    property string error: ""
    property string good: ""
    readonly property var admin: SetHelp.admin
    readonly property bool busy: admin.working && ["add", "drop"].includes(admin.now?.[0][0]) && admin.now[0][1] === "charge"
    readonly property string names: hidden.filter(k => !Charge.asked.some(d => d.kind === k)).map(k => Charge.kinds[k][1]).join(", ")
    function act(what) { error = ""; good = ""; admin.run([what, "charge"]) }
    Component.onCompleted: { Charge.look(); admin.run(["parts"]) }
    Connections {
        target: card.admin
        function onSaid(args, d) {
            if (d.receivers) card.hidden = d.receivers
            if (d.parts) card.part = d.parts.charge
            if (args[1] === "charge") { card.error = d.error ?? ""; if (!d.error) card.good = args[0] === "add" ? "Done. The first numbers come in a few seconds." : "The service is gone."; soon.tries = 8; soon.start() }
        }
    }
    Timer { id: soon; property int tries; interval: 1500; repeat: true; onTriggered: { Charge.look(); if (--tries <= 0) stop() } }

    icon: "battery"; title: T.tr("Battery of wireless devices"); sub: T.tr("Mouse, keyboard, headset and others")
    Repeater {
        model: Charge.every
        SetLine {
            id: one; required property var modelData
            icon: modelData.sign; text: modelData.name || modelData.title
            sub: [modelData.name ? modelData.title : "", modelData.off ? T.tr("Connected, but switched off") : modelData.charging ? T.tr("Charging") : modelData.guess ? T.tr("Measuring") : ""].filter(x => x).join(" · ")
            Icon { visible: !one.modelData.off; implicitSize: 22; name: one.modelData.level }
            Text { visible: !one.modelData.off; text: one.modelData.guess && one.modelData.charging ? "" : one.modelData.text; color: one.modelData.charge <= 15 && !one.modelData.charging ? Theme.bad : Theme.ink; font.pixelSize: 14; font.weight: Font.DemiBold; font.features: { "tnum": 1 } }
        }
    }
    Text { visible: Charge.every.length === 0 && (card.part === "yes" || card.part === "old"); Layout.fillWidth: true; wrapMode: Text.Wrap; text: T.tr("Nothing with a battery of its own is connected right now."); color: Theme.dim; font.pixelSize: 13 }
    SetLine { text: T.tr("Show in the top bar"); sub: T.tr("A sign and a number for each of them"); SetSwitch { name: T.tr("Show in the top bar"); on: Prefs.charge; onHit: Prefs.set("charge", !on) } }

    SetNote { text: T.tr(card.error) }
    SetNote { bad: false; text: T.tr(card.good) }
    SetWait { visible: card.busy; step: card.admin.step; word: T.tr("This takes a few seconds") }
    SetLine {
        visible: card.part === "no" && !card.busy; text: card.names ? T.tr("Not shown yet:") + " " + card.names : T.tr("Devices with a USB receiver of their own")
        sub: T.tr("They tell their battery only to the administrator. A small service can ask them; it changes nothing on them.")
    }
    SetLine { visible: card.part === "old" && !card.busy; text: T.tr("The service is from an older Avela"); sub: T.tr("The new one notices sooner when something is switched on.") }
    SetWays {
        visible: (card.part === "no" || card.part === "old") && !card.busy; usable: !card.admin.working; word: card.part === "old" ? T.tr("Renew it") : T.tr("Set it up"); onDone: card.act("add")
        command: Prefs.folder + "/session/part.sh add charge"; about: T.tr("part.sh gives the administrator a copy of three files, puts them where nobody else can change them and starts the service. sudo asks for your password first.")
    }
    SetLine {
        visible: (card.part === "yes" || card.part === "old") && !card.busy; text: T.tr("Service for USB receivers"); sub: T.tr("Asks them every five minutes. Without it, only Bluetooth devices and a few others are shown.")
        SetSure { word: T.tr("Take it away"); usable: !card.admin.working; onDone: card.act("drop") }
    }
}
