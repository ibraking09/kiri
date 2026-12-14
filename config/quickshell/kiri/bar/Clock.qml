import QtQuick
import Quickshell
import qs
import qs.components
import qs.services

// 22:41 · Thu 10 Dec   — click → calendar
MouseArea {
    id: root
    property var barWindow
    implicitWidth: row.implicitWidth + 16
    implicitHeight: 24
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: Ui.toggleSheet("calendar", barWindow.itemPosition(root).x + width / 2)
    onWidthChanged: register()
    Component.onCompleted: register()
    function register() { if (barWindow) Ui.anchorX["calendar"] = () => barWindow.itemPosition(root).x + width / 2 }

    SystemClock { id: clock; precision: SystemClock.Minutes }

    Rectangle {
        anchors.fill: parent; radius: Theme.radiusSm
        color: Theme.graphite
        opacity: root.containsMouse || Ui.sheet === "calendar" ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Style.fast } }
    }
    Row {
        id: row
        anchors.centerIn: parent
        spacing: 10
        Label {
            text: Qt.formatDateTime(clock.date, "HH:mm")
            color: Theme.washi
            font.weight: Font.Medium
        }
        Label {
            text: Qt.formatDateTime(clock.date, "ddd d MMM")
            color: Theme.stone
            font.pixelSize: Style.small
            anchors.baseline: parent.children[0].baseline
        }
    }
}
