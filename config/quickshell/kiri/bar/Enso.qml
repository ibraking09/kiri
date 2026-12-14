import QtQuick
import qs
import qs.components
import qs.services

// The only mark on the desktop: an ensō. Click → launcher.
MouseArea {
    id: root
    implicitWidth: 24; implicitHeight: 24
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    onClicked: Ui.toggleLauncher("apps")
    Icon {
        anchors.centerIn: parent
        name: "enso"
        size: 18
        color: root.containsMouse || Ui.launcher ? Theme.washi : Theme.silver
    }
}
