import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.SystemTray
import qs
import qs.services

// Third-party tray icons, desaturated to sit in the monochrome bar; colour returns on hover.
Row {
    id: root
    property var barWindow
    // Helium preloads in the background (kiri-helium.service); its icon for that is left out.
    readonly property var items: SystemTray.items.values.filter(i =>
        !(i.id.startsWith("chrome_status_icon_") && i.tooltipTitle === "Helium"))
    spacing: 4
    Repeater {
        model: ScriptModel { values: root.items }
        MouseArea {
            id: item
            required property SystemTrayItem modelData
            width: 24; height: 24
            hoverEnabled: true
            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
            cursorShape: Qt.PointingHandCursor
            onClicked: e => {
                if (e.button === Qt.RightButton || modelData.onlyMenu) {
                    if (modelData.hasMenu) Ui.openTrayMenu(modelData, root.barWindow.itemPosition(item).x + width / 2)
                } else if (e.button === Qt.MiddleButton) modelData.secondaryActivate()
                else modelData.activate()
            }
            onWheel: e => modelData.scroll(e.angleDelta.y, false)

            Rectangle {
                anchors.fill: parent; radius: Theme.radiusSm
                color: Theme.graphite
                opacity: item.containsMouse ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: Style.fast } }
            }
            IconImage {
                id: img
                anchors.centerIn: parent
                implicitSize: 16
                source: item.modelData.icon
                visible: false
            }
            MultiEffect {
                anchors.fill: img
                source: img
                saturation: item.containsMouse ? 0 : -1
                brightness: item.containsMouse ? 0 : -0.05
                Behavior on saturation { NumberAnimation { duration: Style.normal } }
            }
        }
    }
}
