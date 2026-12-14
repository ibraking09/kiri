import QtQuick
import qs

// Selectable list row with hover/selected plate.
MouseArea {
    id: root
    property bool selected: false
    implicitHeight: Style.rowHeight
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    Rectangle {
        anchors.fill: parent
        radius: Theme.radiusSm
        color: root.selected ? Theme.slate : Theme.graphite
        opacity: root.selected ? 1 : (root.containsMouse ? 1 : 0)
        Behavior on opacity { NumberAnimation { duration: Style.fast } }
    }
}
