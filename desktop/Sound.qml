pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import "I18n.js" as T

Singleton {
    id: root
    readonly property var sink: ours(Pipewire.defaultAudioSink) ? null : Pipewire.defaultAudioSink
    readonly property var source: ours(Pipewire.defaultAudioSource) ? null : Pipewire.defaultAudioSource
    readonly property var out: sink?.ready ? sink.audio : null
    readonly property var mic: source?.ready ? source.audio : null
    readonly property real volume: out?.volume ?? 0
    readonly property bool muted: out?.muted ?? true
    readonly property string icon: !out || muted || volume < .005 ? "audio-volume-muted" : volume < .34 ? "audio-volume-low" : volume < .67 ? "audio-volume-medium" : "audio-volume-high"
    function set(a, v) { if (!a) return; a.volume = Math.max(0, Math.min(1, v)); if (v > 0 && a.muted) a.muted = false }
    // the equaliser and the quiet microphone stand between programs and devices: they are not devices to choose
    function ours(n) { return /^avela\./.test(n?.name ?? "") }
    readonly property var devices: Pipewire.nodes.values.filter(n => n.audio && !n.isStream && !ours(n))
    readonly property var chosenOut: ours(Pipewire.preferredDefaultAudioSink) ? sink : Pipewire.preferredDefaultAudioSink ?? sink
    readonly property var chosenIn: ours(Pipewire.preferredDefaultAudioSource) ? source : Pipewire.preferredDefaultAudioSource ?? source
    function choose(n) { if (n.isSink) Pipewire.preferredDefaultAudioSink = n; else Pipewire.preferredDefaultAudioSource = n }
    // names as a person would say them: [name, where it is plugged in, icon]
    function about(n) {
        const id = n.name ?? "", raw = (n.description || n.nickname || id).replace(/\s*Audio\/(Sink|Source)\S*( \w+)?$/i, "").trim() || id, text = raw.charAt(0).toUpperCase() + raw.slice(1), all = (id + " " + text).toLowerCase()
        const head = /head(set|phone)|earbud|airpod/.test(all), way = /^bluez/.test(id) ? "Bluetooth" : /\.usb-/.test(id) ? "USB" : /hdmi|displayport/.test(all) ? T.tr("Display") : /\.pci-|platform/.test(id) ? T.tr("Built in") : ""
        return [text, way, !n.isSink ? head ? "audio-headset" : "audio-input-microphone" : head ? "audio-headphones" : /hdmi|displayport/.test(all) ? "preferences-desktop-display" : "audio-speakers"]
    }
    PwObjectTracker { objects: [root.sink, root.source].filter(x => x) }
}
