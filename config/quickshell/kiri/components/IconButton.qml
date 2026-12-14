import QtQuick
import qs

// Bar / sheet icon button: silver at rest, washi + graphite plate on hover.
MouseArea {
    id: root
    property string icon
    property color tint: containsMouse || active ? Theme.washi : Theme.silver
    property bool active: false
    property real iconSize: 16
    property bool dot: false            // shu indicator
    implicitWidth: 28
    implicitHeight: 24
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton

    Rectangle {
        anchors.fill: parent
        radius: Theme.radiusSm
        color: Theme.graphite
        opacity: root.containsMouse || root.active ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Style.fast } }
    }
    Icon {
        anchors.centerIn: parent
        name: root.icon
        size: root.iconSize
        color: root.tint
    }
    Rectangle {
        visible: root.dot
        width: 5; height: 5; radius: 2.5
        color: Theme.shu
        x: parent.width / 2 + 4
        y: 4
    }
}
