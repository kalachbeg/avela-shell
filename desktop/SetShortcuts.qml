import QtQuick
import Quickshell.Io
import "I18n.js" as T

// Shortcuts as on Windows, or KDE's own.
SetLine {
    id: line
    property string mode: ""
    text: T.tr("Shortcuts"); sub: mode === "windows" ? T.tr("As on Windows: Win+Tab, Win+Shift+S, Win+R, Win+Up") : T.tr("Copy, paste and Alt+Tab are the same in both")
    Process { id: run; running: true; command: ["python3", "-I", Prefs.folder + "/session/shortcuts.py"]; stdout: StdioCollector { onStreamFinished: { try { line.mode = JSON.parse(text).mode } catch (e) { console.warn("shortcuts:", e) } } } }
    Repeater { model: [["windows", "Windows"], ["linux", "Linux"]]; SetPill { required property var modelData; choice: true; text: modelData[1]; on: line.mode === modelData[0]; usable: line.mode !== ""; onHit: { line.mode = modelData[0]; run.exec([...run.command.slice(0, 3), modelData[0]]) } } }
}
