import QtQuick
import qs

// 2 px track, 12 px knob. value 0..1. Scroll adjusts by 5 %.
Item {
    id: root
    property real value: 0
    property bool muted: false
    signal moved(real v)
    implicitHeight: 20
    implicitWidth: 200

    readonly property real shown: drag.pressed ? drag.live : value
    Rectangle {
        id: track
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width; height: 2; radius: 1
        color: Theme.slate
        Rectangle {
            width: Math.max(0, Math.min(1, root.shown)) * parent.width
            height: parent.height; radius: 1
            color: root.muted ? Theme.ash : Theme.silver
        }
    }
    Rectangle {
        width: 12; height: 12; radius: 6
        anchors.verticalCenter: parent.verticalCenter
        x: Math.max(0, Math.min(1, root.shown)) * (root.width - width)
        color: root.muted ? Theme.stone : Theme.washi
        scale: drag.pressed || drag.containsMouse ? 1.15 : 1
        Behavior on scale { NumberAnimation { duration: Style.fast } }
    }
    MouseArea {
        id: drag
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        property real live: 0
        function upd(mx) { live = Math.max(0, Math.min(1, mx / width)); root.moved(live) }
        onPressed: e => upd(e.x)
        onPositionChanged: e => { if (pressed) upd(e.x) }
        onWheel: e => root.moved(Math.max(0, Math.min(1, root.value + (e.angleDelta.y > 0 ? 0.05 : -0.05))))
    }
}
