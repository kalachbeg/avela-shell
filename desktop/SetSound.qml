import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import "I18n.js" as T

SetPage {
    id: pg
    property bool canPlay: false      // there is a sound to play and something that plays it
    readonly property string play: "for f in /usr/share/sounds/freedesktop/stereo/audio-test-signal.oga /usr/share/sounds/freedesktop/stereo/complete.oga /usr/share/sounds/ocean/stereo/bell.oga /usr/share/sounds/oxygen/stereo/bell.ogg; do [ -r $f ] && "
    Process { running: true; command: ["sh", "-c", "command -v pw-play >/dev/null && { " + pg.play + "exit 0; done; }; exit 1"]; onExited: code => pg.canPlay = code === 0 }
    Process { id: test; command: ["sh", "-c", pg.play + "exec pw-play $f; done"] }

    // names as a person would say them: [name, where it is plugged in, icon]
    function about(n) {
        const id = n.name ?? "", raw = (n.description || n.nickname || id).replace(/\s*Audio\/(Sink|Source)\S*( \w+)?$/i, "").trim() || id, text = raw.charAt(0).toUpperCase() + raw.slice(1), all = (id + " " + text).toLowerCase()
        const head = /head(set|phone)|earbud|airpod/.test(all), way = /^bluez/.test(id) ? "Bluetooth" : /\.usb-/.test(id) ? "USB" : /hdmi|displayport/.test(all) ? T.tr("Display") : /\.pci-|platform/.test(id) ? T.tr("Built in") : ""
        return [text, way, !n.isSink ? head ? "audio-headset" : "audio-input-microphone" : head ? "audio-headphones" : /hdmi|displayport/.test(all) ? "preferences-desktop-display" : "audio-speakers"]
    }
    component Devices: Repeater {
        property bool out
        readonly property var chosen: out ? Pipewire.preferredDefaultAudioSink ?? Sound.sink : Pipewire.preferredDefaultAudioSource ?? Sound.source
        model: ScriptModel { values: Pipewire.nodes.values.filter(n => n.audio && !n.isStream && n.isSink === out) }
        SetRow { required property var modelData; readonly property var what: pg.about(modelData); icon: what[2]; text: what[0]; sub: what[1]; on: modelData === chosen; onHit: { if (out) Pipewire.preferredDefaultAudioSink = modelData; else Pipewire.preferredDefaultAudioSource = modelData } }
    }
    SetCard { icon: "audio-speakers"; title: T.tr("Playback"); sub: Sound.sink ? pg.about(Sound.sink)[0] : ""
        SetSlide { visible: !!Sound.out; name: T.tr("Playback"); icon: Sound.icon; clickable: true; value: Sound.volume; muted: Sound.muted; onMoved: v => Sound.set(Sound.out, v); onIconClicked: Sound.out.muted = !Sound.out.muted }
        SetEmpty { visible: outs.count === 0; icon: "audio-speakers"; title: T.tr("No device found"); text: T.tr("Plug in loudspeakers or headphones. They appear here by themselves.") }
        Devices { id: outs; out: true }
        SetLine { visible: pg.canPlay && outs.count > 0; text: T.tr("Try it"); sub: T.tr("Plays a short sound on the chosen device"); SetPill { text: T.tr("Play"); usable: !test.running; onHit: test.running = true } } }
    SetCard { icon: "audio-input-microphone"; title: T.tr("Microphone"); sub: Sound.source ? pg.about(Sound.source)[0] : ""
        SetSlide { visible: !!Sound.mic; name: T.tr("Microphone"); icon: muted ? "microphone-sensitivity-muted" : "microphone-sensitivity-high"; clickable: true; value: Sound.mic?.volume ?? 0; muted: Sound.mic?.muted ?? false; onMoved: v => Sound.set(Sound.mic, v); onIconClicked: Sound.mic.muted = !Sound.mic.muted }
        RowLayout {      // what the microphone hears right now
            id: hears; visible: !!Sound.mic; Layout.fillWidth: true; spacing: 12
            readonly property real level: Sound.mic?.muted ? 0 : Math.min(1, Math.cbrt(ear.peak))      // as loud as it sounds
            PwNodePeakMonitor { id: ear; node: Sound.source; enabled: hears.visible }
            Text { text: T.tr("It hears"); color: Theme.dim; font.pixelSize: 13 }
            Row {
                id: lamps; Layout.fillWidth: true; Layout.preferredHeight: 8; spacing: 4; Accessible.role: Accessible.ProgressBar; Accessible.name: T.tr("It hears") + " " + Math.round(hears.level * 100) + "%"
                Repeater { model: 24; Rectangle { required property int index; width: (lamps.width - 23 * 4) / 24; height: 8; radius: 4; color: hears.level * 24 > index + .3 ? index > 20 ? "#ff8a7a" : Theme.fill : Qt.alpha(Theme.ink, .1); Behavior on color { ColorAnimation { duration: 90 } } } }
            }
        }
        SetEmpty { visible: ins.count === 0; icon: "audio-input-microphone"; title: T.tr("No microphone"); text: T.tr("Plug one in, or connect a headset. It appears here by itself.") }
        Devices { id: ins; out: false } }
}
