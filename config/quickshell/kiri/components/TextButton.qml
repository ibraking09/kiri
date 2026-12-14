import QtQuick
import qs

MouseArea {
    id: root
    property string text
    property color tint: containsMouse ? Theme.washi : Theme.stone
    implicitWidth: lbl.implicitWidth + 12
    implicitHeight: 24
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    Rectangle { anchors.fill: parent; radius: Theme.radiusSm; color: Theme.graphite; opacity: root.containsMouse ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Style.fast } } }
    Label { id: lbl; anchors.centerIn: parent; text: root.text; color: root.tint; font.pixelSize: Style.small }
}
