import QtQuick
import qs

// Minimal switch: 28×16 track, hairline when off, washi when on.
MouseArea {
    id: root
    property bool checked: false
    signal toggled()
    implicitWidth: 28; implicitHeight: 16
    cursorShape: Qt.PointingHandCursor
    onClicked: toggled()
    Rectangle {
        anchors.fill: parent; radius: 8
        color: root.checked ? Theme.washi : "transparent"
        border.width: 1
        border.color: root.checked ? Theme.washi : Theme.ash
        Behavior on color { ColorAnimation { duration: Style.normal } }
    }
    Rectangle {
        width: 10; height: 10; radius: 5
        anchors.verticalCenter: parent.verticalCenter
        x: root.checked ? parent.width - width - 3 : 3
        color: root.checked ? Theme.ink : Theme.stone
        Behavior on x { NumberAnimation { duration: Style.normal; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.kiri } }
    }
}
