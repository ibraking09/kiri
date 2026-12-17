import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import Quickshell.Services.Mpris
import qs
import qs.components
import qs.services

Sheet {
    name: "audio"
    cardWidth: 340
    readonly property var player: Mpris.players.values.find(p => p.isPlaying) ?? Mpris.players.values[0] ?? null

    // output
    Caption { text: "Output" }
    VolumeRow { icon: Audio.icon; value: Audio.volume; muted: Audio.muted
        onIconClicked: Audio.toggleMute(); onMoved: v => Audio.setVolume(v) }
    Column {
        width: parent.width; spacing: 2
        Repeater {
            model: ScriptModel { values: Audio.sinks }
            DeviceRow { required property var modelData; node: modelData; current: Audio.sink === modelData
                onClicked: Pipewire.preferredDefaultAudioSink = modelData }
        }
    }

    Hairline { width: parent.width }

    // input
    Caption { text: "Input" }
    VolumeRow { icon: Audio.micMuted ? "mic-mute" : "mic"; value: Audio.micVolume; muted: Audio.micMuted
        onIconClicked: Audio.toggleMic(); onMoved: v => Audio.setMic(v) }
    Column {
        width: parent.width; spacing: 2
        Repeater {
            model: ScriptModel { values: Audio.sources }
            DeviceRow { required property var modelData; node: modelData; current: Audio.source === modelData
                onClicked: Pipewire.preferredDefaultAudioSource = modelData }
        }
    }

    // apps
    Hairline { width: parent.width; visible: Audio.streams.length > 0 }
    Caption { text: "Apps"; visible: Audio.streams.length > 0 }
    Repeater {
        model: ScriptModel { values: Audio.streams }   // rows survive other nodes changing, so a drag isn't cut off
        Column {
            required property var modelData
            width: parent.width; spacing: 2
            Label { text: Audio.streamLabel(modelData); font.pixelSize: Style.small; width: parent.width }
            Slider { width: parent.width; value: modelData.audio?.volume ?? 0; muted: modelData.audio?.muted ?? false
                onMoved: v => { if (modelData.audio) modelData.audio.volume = v } }
        }
    }

    // now playing
    Hairline { width: parent.width; visible: player !== null }
    Item {
        visible: player !== null
        width: parent.width; height: 40
        Column {
            anchors { left: parent.left; right: controls.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
            Label { width: parent.width; text: player?.trackTitle || player?.identity || ""; color: Theme.washi }
            Label { width: parent.width; text: player?.trackArtist ?? ""; color: Theme.stone; font.pixelSize: Style.small; visible: text.length > 0 }
        }
        Row {
            id: controls
            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            IconButton { icon: "prev"; enabled: player?.canGoPrevious ?? false; onClicked: player.previous() }
            IconButton { icon: player?.isPlaying ? "pause" : "play"; onClicked: player.togglePlaying() }
            IconButton { icon: "next"; enabled: player?.canGoNext ?? false; onClicked: player.next() }
        }
    }

    Item {
        width: parent.width; height: 24
        TextButton { anchors.right: parent.right; text: "Advanced…"
            onClicked: { Ui.sheet = ""; Ui.launch(["pavucontrol"]) } }
    }

    component VolumeRow: Item {
        id: vr
        property string icon
        property real value
        property bool muted
        signal iconClicked()
        signal moved(real v)
        width: parent.width; height: 28
        IconButton { id: ib; anchors.verticalCenter: parent.verticalCenter; icon: vr.icon
            tint: vr.muted ? Theme.stone : (containsMouse ? Theme.washi : Theme.silver); onClicked: vr.iconClicked() }
        Slider { anchors { left: ib.right; leftMargin: 8; right: pct.left; rightMargin: 10; verticalCenter: parent.verticalCenter }
            value: vr.value; muted: vr.muted; onMoved: v => vr.moved(v) }
        Label { id: pct; anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            width: 34; horizontalAlignment: Text.AlignRight
            text: vr.muted ? "—" : Math.round(vr.value * 100); color: Theme.stone; font.pixelSize: Style.small }
    }

    component DeviceRow: ListRow {
        id: dr
        property var node
        property bool current
        width: parent.width
        height: 30
        Label { anchors { left: parent.left; leftMargin: 8; right: chk.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
            text: Audio.label(dr.node); color: dr.current ? Theme.washi : Theme.silver; font.pixelSize: Style.small }
        Icon { id: chk; anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
            name: "check"; size: 14; color: Theme.washi; visible: dr.current }
    }
}
