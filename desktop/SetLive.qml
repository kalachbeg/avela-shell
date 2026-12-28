import QtQuick
import QtQuick.Dialogs
import QtQuick.Layouts
import Quickshell.Io
import "I18n.js" as T

// Moving wallpapers, on the wallpaper page.
SetCard {
    id: card
    signal chosen(string file)
    property string trouble: ""
    function play(f) { if (look.running) return; trouble = ""; look.file = f; look.running = true }
    icon: "video-x-generic"; title: T.tr("Moving wallpaper"); sub: T.tr("Rests behind full windows, in games and on battery")
    SetLine { text: T.tr("Living pictures"); sub: T.tr("Mist and light move in Avela's own pictures"); SetSwitch { name: T.tr("Living pictures"); on: Live.moving; onHit: Live.set("moving", !on) } }
    SetLine {
        text: T.tr("Your own video"); sub: Live.film ? Live.video.replace(/^.*\//, "") : T.tr("Plays without sound, over and over. GIF and animated WebP work too.")
        SetPill { visible: Live.film; text: T.tr("Stop"); onHit: Live.set("video", "") }
        SetPill { text: T.tr("Choose a video"); usable: !look.running; onHit: ask.open() }
    }
    SetNote { text: card.trouble }
    FileDialog {
        id: ask; title: T.tr("Choose a video"); nameFilters: [T.tr("Videos") + " (*.mp4 *.m4v *.mkv *.webm *.mov *.avi *.ogv *.gif *.webp)"]
        onAccepted: card.play(decodeURIComponent(selectedFile.toString().replace("file://", "")))
    }
    Process {
        id: look
        property string file
        command: ["python3", "-I", Live.helper, "still", file, Live.still]
        stdout: StdioCollector {
            onStreamFinished: {
                let r = {}; try { r = JSON.parse(text) } catch (e) {}
                if (r.still) { Live.play(look.file, r.still); card.chosen(r.still) }
                else card.trouble = r.error === "single" ? T.tr("This picture does not move. It can be chosen below like any other.") : T.tr("This file cannot be played. The wallpaper stays as it was.")
            }
        }
    }
}
