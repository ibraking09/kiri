pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: root
    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource
    readonly property real volume: sink?.audio?.volume ?? 0
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property real micVolume: source?.audio?.volume ?? 0
    readonly property bool micMuted: source?.audio?.muted ?? false

    readonly property var sinks: Pipewire.nodes.values.filter(n => n.audio && n.isSink && !n.isStream)
    readonly property var sources: Pipewire.nodes.values.filter(n => n.audio && !n.isSink && !n.isStream)
    readonly property var streams: Pipewire.nodes.values.filter(n => n.audio && n.isStream && n.isSink)

    readonly property string icon: muted ? "vol-mute" : volume < 0.01 ? "vol-0" : volume < 0.5 ? "vol-1" : "vol-2"

    function setVolume(v) { if (sink?.audio) { sink.audio.muted = false; sink.audio.volume = Math.max(0, Math.min(1, v)) } }
    function nudge(d) { setVolume(volume + d) }
    function toggleMute() { if (sink?.audio) sink.audio.muted = !sink.audio.muted }
    function setMic(v) { if (source?.audio) { source.audio.muted = false; source.audio.volume = Math.max(0, Math.min(1, v)) } }
    function toggleMic() { if (source?.audio) source.audio.muted = !source.audio.muted }
    function label(n) { return n?.description || n?.nickname || n?.name || "Unknown" }
    function streamLabel(n) { return n?.properties["application.name"] || n?.description || n?.name || "App" }

    // Nodes must be tracked for their audio properties to be live.
    PwObjectTracker { objects: [root.sink, root.source].concat(root.sinks, root.sources, root.streams) }
}
