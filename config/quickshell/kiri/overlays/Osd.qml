import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import qs.components
import qs.services

// Volume / mute feedback: small glass card bottom-centre, never takes input.
PanelWindow {
    id: osd
    anchors.bottom: true
    margins.bottom: 72 - Style.shadowPad
    implicitWidth: 240 + Style.shadowPad * 2
    implicitHeight: 44 + Style.shadowPad * 2
    exclusiveZone: 0
    color: "transparent"
    visible: card.opacity > 0.01
    WlrLayershell.namespace: "kiri-osd"
    WlrLayershell.layer: WlrLayer.Overlay
    mask: Region {}

    property bool shown: false
    property bool mic: false
    property bool armed: false
    Timer { interval: 1500; running: true; onTriggered: osd.armed = true }   // ignore startup values
    Timer { id: hide; interval: 1200; onTriggered: osd.shown = false }
    function poke(isMic) { if (!armed || Ui.sheet === "audio") return; mic = isMic; shown = true; hide.restart() }

    Connections { target: Audio; function onVolumeChanged() { osd.poke(false) } function onMutedChanged() { osd.poke(false) }
                                 function onMicMutedChanged() { osd.poke(true) } }

    Glass {
        id: card
        x: Style.shadowPad; y: Style.shadowPad + (osd.shown ? 0 : 6)
        width: 240; height: 44
        opacity: osd.shown ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: osd.shown ? Style.normal : 260 } }
        Behavior on y { NumberAnimation { duration: Style.normal; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.kiri } }

        readonly property bool muted: osd.mic ? Audio.micMuted : Audio.muted
        readonly property real level: osd.mic ? Audio.micVolume : Audio.volume
        Icon { id: oi; anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter }
            name: osd.mic ? (card.muted ? "mic-mute" : "mic") : Audio.icon; color: card.muted ? Theme.stone : Theme.washi }
        Rectangle {
            anchors { left: oi.right; leftMargin: 12; right: val.left; rightMargin: 12; verticalCenter: parent.verticalCenter }
            height: 2; radius: 1; color: Theme.slate
            Rectangle { height: 2; radius: 1; color: card.muted ? Theme.ash : Theme.washi
                width: parent.width * Math.min(1, card.level)
                Behavior on width { NumberAnimation { duration: Style.fast } } }
        }
        Label { id: val; anchors { right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
            width: 28; horizontalAlignment: Text.AlignRight
            text: card.muted ? "—" : Math.round(card.level * 100); color: Theme.stone; font.pixelSize: Style.small }
    }
}
