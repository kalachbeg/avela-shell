pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "I18n.js" as T

// Words in a picture or a window become text to paste. Spectacle does it with tesseract; this only knows the way there.
Singleton {
    id: root
    readonly property string mine: { const n = Qt.locale().name.split("_")[0]; return { da: "dan", tr: "tur", de: "deu", fr: "fra", es: "spa", it: "ita", nl: "nld", sv: "swe", nb: "nor", nn: "nor", no: "nor", fi: "fin", pl: "pol", pt: "por", cs: "ces", ru: "rus", uk: "ukr", ar: "ara", el: "ell", hu: "hun", ro: "ron" }[n] ?? "eng" }
    readonly property string language: { const n = Qt.locale().nativeLanguageName; return n.charAt(0).toUpperCase() + n.slice(1) }
    property bool asked: false
    property bool here: false        // Spectacle and tesseract are installed
    property var data: []            // the languages there is data for
    property var chosen: ["eng"]     // the ones Spectacle reads
    readonly property bool knows: data.includes(mine)
    readonly property bool ready: here && knows && chosen.includes(mine)
    function look() { ask.running = true }
    Component.onCompleted: look()
    Process {
        id: ask; command: ["sh", "-c", "command -v spectacle >/dev/null && command -v tesseract >/dev/null && echo here; echo; kreadconfig6 --file spectaclerc --group General --key ocrLanguages --default eng; tesseract --list-langs 2>/dev/null"]
        stdout: StdioCollector { onStreamFinished: { const l = text.split("\n"), i = l.indexOf(""); root.here = l[0] === "here"; root.chosen = (l[i + 1] ?? "").split(","); root.data = l.slice(i + 2).filter(x => /^\w+$/.test(x)); root.asked = true } }
    }
    function add() { put.exec(["kwriteconfig6", "--file", "spectaclerc", "--group", "General", "--key", "ocrLanguages", [mine, ...chosen.filter(c => c && c !== mine)].join(",")]) }
    Process { id: put; onExited: root.look() }
    readonly property var start: ["sh", "-c", "sleep .4; exec spectacle -r"]      // what was open has gone from the picture by then
}
