import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import "I18n.js" as T

// Firefox and Helium in the colours of the desktop (session/firefox.sh, session/helium.sh). Only those that are used here are shown.
SetCard {
    id: card
    property string firefox      // glass, on, off; empty: not here
    property string helium
    property string wrong
    icon: "internet-web-browser"; title: T.tr("Browsers"); sub: T.tr("In the colours of your desktop, also when they change"); visible: firefox !== "" || helium !== ""
    function run(name, how) { wrong = ""; work.exec([Prefs.folder + "/session/" + name + ".sh", how]) }
    function look() { ask.exec(["sh", "-c", 'for n in firefox helium; do echo "$n $("$0/session/$n.sh" status 2>/dev/null)"; done', Prefs.folder]) }
    Component.onCompleted: look()
    Process { id: ask; stdout: StdioCollector { onStreamFinished: { const l = text.split("\n"); card.firefox = l[0]?.split(" ")[1] ?? ""; card.helium = l[1]?.split(" ")[1] ?? "" } } }
    Process { id: work; stderr: StdioCollector { id: said } onExited: code => { if (code) card.wrong = T.tr("That did not work: %1").replace("%1", T.tr(said.text.trim().split("\n").pop())); card.look() } }
    SetLine { visible: card.firefox !== ""; text: "Firefox"; sub: T.tr("Seen after the next start of Firefox"); enabled: !work.running
        SetChoice { model: [["off", T.tr("As it was")], ["on", T.tr("Your colours")], ["glass", T.tr("Your colours and glass")]]; value: card.firefox; onPick: v => card.run("firefox", v) } }
    SetLine { visible: card.helium !== ""; text: "Helium"; sub: T.tr("Close Helium before you change this"); enabled: !work.running
        SetSwitch { name: "Helium"; on: card.helium === "on"; onHit: card.run("helium", on ? "off" : "on") } }
    SetNote { text: card.wrong }
}
