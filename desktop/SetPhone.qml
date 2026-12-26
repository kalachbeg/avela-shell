import QtQuick
import QtQuick.Layouts
import Quickshell
import "I18n.js" as T

// Pairing with a phone. Nothing is paired without a click here or on the phone.
SetPage {
    id: pg
    readonly property var st: Phone.st
    readonly property bool on: st.state === "on"
    readonly property var asking: st.devices.filter(d => d.asks)
    readonly property var found: st.devices.filter(d => !d.paired && !d.asks && d.near)
    Component.onCompleted: { Phone.page = true; search.start() }
    Component.onDestruction: Phone.page = false
    Timer { id: search; interval: 600; onTriggered: Phone.ask("look", "") }

    component Key: Text { property string key; visible: key !== ""; text: key.replace(/(.{4})(?=.)/g, "$1 "); textFormat: Text.PlainText; color: Theme.ink; font { family: "monospace"; pixelSize: 24; weight: Font.DemiBold; letterSpacing: 2 } Accessible.name: T.tr("Key") + ": " + text }

    SetCard {
        visible: pg.st.state === "missing"
        SetEmpty { icon: "smartphone"; title: T.tr("KDE Connect is not installed"); text: T.tr("Install the package kdeconnect on this computer and the app KDE Connect on your phone. Then they find each other here.") }
        SetGet { packages: "kdeconnect"; onHere: search.restart() }
    }
    SetCard {
        visible: pg.st.state === "off" || pg.st.state === "silent"
        SetEmpty { icon: "smartphone"; title: T.tr("KDE Connect is not running"); text: T.tr("It connects this computer with your phone, only on your own network."); SetPill { visible: pg.st.state === "off"; text: T.tr("Start"); onHit: Phone.ask("start", "") } }
    }
    Repeater {
        model: ScriptModel { values: pg.asking; objectProp: "id" }
        SetCard {
            id: req; required property var modelData
            icon: Phone.face(modelData); title: modelData.name; sub: T.tr("wants to pair with this computer")
            Key { key: req.modelData.key }
            Text { Layout.fillWidth: true; wrapMode: Text.Wrap; text: T.tr("Accept only if you started this yourself and the phone shows the same key."); color: Theme.dim; font.pixelSize: 12 }
            Row { spacing: 8
                SetPill { text: T.tr("Accept"); usable: req.modelData.key !== ""; onHit: Phone.ask("accept", req.modelData.id, { key: req.modelData.key }) }
                SetPill { text: T.tr("Refuse"); onHit: Phone.ask("refuse", req.modelData.id) } }
        }
    }
    SetCard {
        icon: "smartphone"; title: T.tr("Paired"); sub: T.tr("Drop files on a device to send them"); visible: pg.on && Phone.mine.length > 0
        Repeater {
            model: ScriptModel { values: Phone.mine; objectProp: "id" }
            Item {
                id: mine; required property var modelData
                readonly property bool share: modelData.near && modelData.can.includes("share")
                Layout.fillWidth: true; implicitHeight: line.implicitHeight
                DropArea { id: drop; anchors.fill: parent; enabled: mine.share; keys: ["text/uri-list"]; onDropped: e => { e.accept(Qt.CopyAction); Phone.ask("send", mine.modelData.id, { files: Phone.links(e) }) } }
                RowLayout {
                    id: line; width: parent.width; spacing: 12
                    SetFace { icon: Phone.face(mine.modelData); lively: mine.modelData.near }
                    SetLine {
                        lit: drop.containsDrag; text: mine.modelData.name
                        sub: Phone.told(mine.modelData.id, "sent") ? T.tr("Sent") : Phone.told(mine.modelData.id, "nothing") ? T.tr("Only files can be sent, not folders") : Phone.told(mine.modelData.id, "failed") ? T.tr("That did not work. Is the phone still near?") : !mine.modelData.near ? T.tr("Out of reach") : T.tr("Connected") + (mine.modelData.charge >= 0 ? " · " + mine.modelData.charge + "%" : "")
                        SetPill { visible: mine.share; text: T.tr("Send files"); usable: Phone.waits === ""; onHit: Phone.ask("choose", mine.modelData.id, { title: T.tr("Send files") }) }
                        SetSure { word: T.tr("Unpair"); onDone: Phone.ask("unpair", mine.modelData.id) }
                    }
                }
            }
        }
    }
    SetCard {
        icon: "edit-find"; title: T.tr("Found nearby"); sub: T.tr("Your phone needs the app KDE Connect and the same network."); visible: pg.on
        corner: SetPill { text: T.tr("Search again"); onHit: Phone.ask("look", "") }
        SetLine { visible: pg.found.length === 0 && Phone.mine.length > 0; text: T.tr("No new phone found") }
        SetEmpty { visible: pg.found.length === 0 && Phone.mine.length === 0; icon: "smartphone"; title: T.tr("No new phone found"); text: T.tr("Open KDE Connect on the phone. This computer is called {name} there.").replace("{name}", () => pg.st.me || "?") }
        Repeater {
            model: ScriptModel { values: pg.found; objectProp: "id" }
            ColumnLayout {
                id: dev; required property var modelData
                Layout.fillWidth: true; spacing: 10
                RowLayout { spacing: 12
                    SetFace { icon: Phone.face(dev.modelData) }
                    SetLine { text: dev.modelData.name; sub: dev.modelData.asked ? T.tr("Accept it on the phone if it shows the same key:") : dev.modelData.failed ? T.tr("It was refused, or nobody answered") : ""
                        SetPill { text: dev.modelData.asked ? T.tr("Cancel") : T.tr("Pair"); onHit: Phone.ask(dev.modelData.asked ? "cancel" : "pair", dev.modelData.id) } } }
                Key { Layout.leftMargin: 56; key: dev.modelData.asked ? dev.modelData.key : "" }
            }
        }
    }
}
