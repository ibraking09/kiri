import QtQuick
import Quickshell
import qs
import qs.components
import qs.services

Sheet {
    id: nsheet
    name: "notifications"
    cardWidth: 360
    onOpenChanged: if (open) Notifs.markRead()

    Item {
        width: parent.width; height: 24
        Caption { anchors.verticalCenter: parent.verticalCenter; text: "Notifications" }
        Row {
            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            spacing: 8
            Label { anchors.verticalCenter: parent.verticalCenter; text: "Do not disturb"; font.pixelSize: Style.small; color: Theme.stone }
            Toggle { anchors.verticalCenter: parent.verticalCenter; checked: Notifs.dnd; onToggled: Notifs.dnd = !Notifs.dnd }
        }
    }

    // empty state
    Column {
        visible: Notifs.list.length === 0
        width: parent.width; spacing: 8; topPadding: 16; bottomPadding: 16
        Icon { anchors.horizontalCenter: parent.horizontalCenter; name: "enso"; size: 28; color: Theme.ash }
        Label { anchors.horizontalCenter: parent.horizontalCenter; text: "Nothing here"; color: Theme.stone; font.pixelSize: Style.small }
    }

    Flickable {
        visible: Notifs.list.length > 0
        width: parent.width
        height: Math.min(contentHeight, 520)
        contentHeight: list.implicitHeight
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        Column {
            id: list
            width: parent.width; spacing: 6
            Repeater {
                model: ScriptModel { values: Notifs.list.slice().reverse() }
                NotificationCard { required property var modelData; notification: modelData; width: list.width; compact: true }
            }
        }
    }

    Item {
        width: parent.width; height: 24
        visible: Notifs.list.length > 0
        TextButton { anchors.right: parent.right; text: "Clear all"; onClicked: Notifs.clearAll() }
    }
}
