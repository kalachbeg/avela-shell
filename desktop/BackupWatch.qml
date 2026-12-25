import QtQuick
import Quickshell
import Quickshell.Io
import "I18n.js" as T

// Says a word when the last backup is old or one has ended, and lets one start when its disk is plugged in. session/backup.py keeps watch, once a place was chosen.
Scope {
    id: root
    function say(title, text, sign) { note.exec(["notify-send", "-a", T.tr("Backup"), "-i", sign, "-A", "open=" + T.tr("Backup"), "--", title, text]) }
    FileView {
        id: file; path: Quickshell.env("HOME") + "/.config/avela/backup.json"; watchChanges: true; printErrors: false; onFileChanged: reload(); onLoadFailed: watch.running = false
        onLoaded: { let d; try { d = JSON.parse(text()) } catch (e) { return } watch.running = !!d.place }
    }
    // the file is not there before the first choice, and a missing one cannot be watched
    Timer { interval: 60000; running: !watch.running; repeat: true; onTriggered: file.reload() }
    Process {
        id: watch; command: ["python3", "-I", Prefs.folder + "/session/backup.py", "watch"]
        stdout: SplitParser { onRead: line => {
            let d; try { d = JSON.parse(line) } catch (e) { return }
            if (d.end === "") root.say(T.tr("The backup is complete"), T.tr("It can be removed safely in the settings."), "emblem-success")
            else if (d.end && d.end !== "stopped") root.say(T.tr("The backup did not end well"), T.tr("The settings say why. Your earlier backups are as they were."), "dialog-warning")
            else if (d.late > 0) root.say(T.tr("Time for a backup"), T.tr("The last one is %1 days old. Connect the disk when it suits you.").replace("%1", d.late), "preferences-system-backup")
            else if (d.late === -1) root.say(T.tr("Time for a backup"), T.tr("There is no complete backup yet"), "preferences-system-backup")
        } }
    }
    Process { id: note; stdout: StdioCollector { onStreamFinished: if (text.trim() === "open") Quickshell.execDetached([Prefs.folder + "/bin/avela", "settings", "backup"]) } }
}
