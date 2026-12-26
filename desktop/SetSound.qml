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
    Process { id: test; command: ["sh", "-c", pg.play + "exec pw-play --media-role=event $f; done"] }

    component Devices: Repeater {
        property bool out
        model: ScriptModel { values: Sound.devices.filter(n => n.isSink === out) }
        SetRow { required property var modelData; readonly property var what: Sound.about(modelData); icon: what[2]; text: what[0]; sub: what[1]; on: modelData === (modelData.isSink ? Sound.chosenOut : Sound.chosenIn); onHit: Sound.choose(modelData) }
    }
    SetCard { icon: "audio-speakers"; title: T.tr("Playback"); sub: Sound.sink ? Sound.about(Sound.sink)[0] : ""
        SetSlide { visible: !!Sound.out; name: T.tr("Playback"); icon: Sound.icon; clickable: true; value: Sound.volume; muted: Sound.muted; onMoved: v => Sound.set(Sound.out, v); onIconClicked: Sound.out.muted = !Sound.out.muted }
        SetEmpty { visible: outs.count === 0; icon: "audio-speakers"; title: T.tr("No device found"); text: T.tr("Plug in loudspeakers or headphones. They appear here by themselves.") }
        Devices { id: outs; out: true }
        SetLine { visible: pg.canPlay && outs.count > 0; text: T.tr("Try it"); sub: T.tr("Plays a short sound on the chosen device"); SetPill { text: T.tr("Play"); usable: !test.running; onHit: test.running = true } } }
    SetCard { icon: "applications-multimedia"; title: T.tr("Volume of each program"); sub: T.tr("The volume for everything still counts")
        SoundList { id: plays; wide: true; kinds: [true]; Layout.fillWidth: true }
        Text { visible: plays.count === 0; Layout.fillWidth: true; text: T.tr("No program plays right now. The ones that do appear here."); wrapMode: Text.Wrap; color: Theme.dim; font.pixelSize: 13 } }
    SetCard {
        id: tone; visible: !!Sound.sink; icon: "preferences-desktop-sound"; title: T.tr("Equaliser"); sub: Sound.sink ? Sound.about(Sound.sink)[0] : ""
        readonly property string device: Sound.sink?.name ?? ""
        readonly property string gone: Tone.st?.missing.eq ?? ""
        readonly property var me: Tone.eq(device)
        property var mine: null      // the bands while they are being moved
        readonly property var bands: mine ?? me.bands
        property bool fine: false
        onDeviceChanged: mine = null
        onMeChanged: if (!Tone.busy && !later.running) mine = null
        function band(i, v) { const b = bands.slice(); b[i] = Math.round(v * 18 - 9); mine = b; later.restart() }
        Timer { id: later; interval: 140; onTriggered: if (tone.mine) Tone.ask("eq", tone.device, "own", ...tone.mine) }
        corner: SetSwitch { visible: !!Tone.st && tone.gone === ""; name: T.tr("Equaliser"); on: tone.me.on; usable: !Tone.busy || on; onHit: { tone.mine = null; Tone.ask("eq", tone.device, on ? "off" : "on") } }
        Text { visible: tone.gone !== "" || !tone.me.on; Layout.fillWidth: true; text: tone.gone ? T.tr("For this the package is missing:") + " " + tone.gone : T.tr("More bass, clearer voices. Every device keeps its own."); wrapMode: Text.Wrap; color: Theme.dim; font.pixelSize: 13 }
        SetGet { visible: tone.gone !== ""; packages: tone.gone; onHere: Tone.ask("look") }
        Text { visible: Tone.broken(tone.me.on, "avela.eq." + tone.device); Layout.fillWidth: true; text: T.tr("It could not start. The sound goes past it, unchanged."); wrapMode: Text.Wrap; color: Theme.accent; font.pixelSize: 13 }
        SetChoice { visible: tone.me.on; Layout.fillWidth: true; value: tone.mine ? "own" : tone.me.preset; model: [["flat", T.tr("Unchanged")], ["bass", T.tr("More bass")], ["voices", T.tr("Clear voices")], ["headphones", T.tr("Headphones")], ["own", T.tr("Your own")]]
            onPick: v => { if (v === "own") { tone.fine = true; Tone.ask("eq", tone.device, "own", ...tone.bands) } else { tone.mine = null; Tone.ask("eq", tone.device, v) } } }
        ColumnLayout {
            visible: tone.me.on && (tone.fine || tone.me.preset === "own"); Layout.fillWidth: true; spacing: 8
            Repeater { model: [T.tr("Bass"), T.tr("Warmth"), T.tr("Voices"), T.tr("Clarity"), T.tr("Treble")]
                RowLayout {
                    id: line
                    required property string modelData
                    required property int index
                    Layout.fillWidth: true; spacing: 12
                    Text { Layout.preferredWidth: 80; text: line.modelData; color: Theme.dim; font.pixelSize: 13; elide: Text.ElideRight }
                    SetSlide { name: line.modelData; by: 1 / 18; soft: true; value: (tone.bands[line.index] + 9) / 18; readonly property int db: Math.round(shown * 18 - 9); label: (db > 0 ? "+" : db < 0 ? "\u2212" : "") + Math.abs(db) + " dB"; onMoved: v => tone.band(line.index, v) }
                } }
        }
    }
    SetCard { icon: "audio-input-microphone"; title: T.tr("Microphone"); sub: Sound.source ? Sound.about(Sound.source)[0] : ""
        SetSlide { visible: !!Sound.mic; name: T.tr("Microphone"); icon: muted ? "microphone-sensitivity-muted" : "microphone-sensitivity-high"; clickable: true; value: Sound.mic?.volume ?? 0; muted: Sound.mic?.muted ?? false; onMoved: v => Sound.set(Sound.mic, v); onIconClicked: Sound.mic.muted = !Sound.mic.muted }
        RowLayout {      // what the microphone hears right now
            id: hears; visible: !!Sound.mic; Layout.fillWidth: true; spacing: 12
            readonly property real level: Sound.mic?.muted ? 0 : Math.min(1, Math.cbrt(ear.peak))      // as loud as it sounds
            readonly property var quiet: Tone.st?.noise ? Pipewire.nodes.values.find(n => n.name === "avela.mic") ?? null : null      // then what is left after it
            PwObjectTracker { objects: hears.quiet ? [hears.quiet] : [] }
            PwNodePeakMonitor { id: ear; node: hears.quiet ?? Sound.source; enabled: hears.visible }
            Text { text: T.tr("It hears"); color: Theme.dim; font.pixelSize: 13 }
            Row {
                id: lamps; Layout.fillWidth: true; Layout.preferredHeight: 8; spacing: 4; Accessible.role: Accessible.ProgressBar; Accessible.name: T.tr("It hears") + " " + Math.round(hears.level * 100) + "%"
                Repeater { model: 24; Rectangle { required property int index; width: (lamps.width - 23 * 4) / 24; height: 8; radius: 4; color: hears.level * 24 > index + .3 ? index > 20 ? Theme.bad : Theme.fill : Qt.alpha(Theme.ink, .1); Behavior on color { Tint {} } } }
            }
        }
        SetEmpty { visible: ins.count === 0; icon: "audio-input-microphone"; title: T.tr("No microphone"); text: T.tr("Plug one in, or connect a headset. It appears here by itself.") }
        Devices { id: ins; out: false }
        SetLine {
            id: calm; readonly property string gone: Tone.st?.missing.noise ?? ""
            visible: !!Tone.st && ins.count > 0; text: T.tr("Quiet microphone"); sub: gone ? T.tr("For this the package is missing:") + " " + gone : Tone.broken(Tone.st?.noise ?? false, "avela.mic") ? T.tr("It could not start. The microphone works without it.") : T.tr("Takes fans, keys and echo out of what others hear")
            SetSwitch { visible: calm.gone === ""; name: T.tr("Quiet microphone"); on: Tone.st?.noise ?? false; usable: !Tone.busy; onHit: Tone.ask("noise", on ? "off" : "on") }
        }
        SetGet { visible: calm.visible && calm.gone !== ""; packages: calm.gone; onHere: Tone.ask("look") } }
    SetCard { visible: hearing.count > 0; icon: "audio-input-microphone"; title: T.tr("Programs that listen"); sub: T.tr("How loud each one hears the microphone")
        SoundList { id: hearing; on: true; wide: true; kinds: [false]; Layout.fillWidth: true } }
}
