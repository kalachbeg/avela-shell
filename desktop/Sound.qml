pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: root
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    readonly property var out: sink?.ready ? sink.audio : null
    readonly property var mic: source?.ready ? source.audio : null
    readonly property real volume: out?.volume ?? 0
    readonly property bool muted: out?.muted ?? true
    readonly property string icon: !out || muted || volume < .005 ? "audio-volume-muted" : volume < .34 ? "audio-volume-low" : volume < .67 ? "audio-volume-medium" : "audio-volume-high"
    function set(a, v) { if (!a) return; a.volume = Math.max(0, Math.min(1, v)); if (v > 0 && a.muted) a.muted = false }
    PwObjectTracker { objects: [root.sink, root.source].filter(x => x) }
}
