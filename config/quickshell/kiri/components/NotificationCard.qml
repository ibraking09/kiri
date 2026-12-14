import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.Notifications
import qs
import qs.services

// Shared by toasts and the notification centre.
MouseArea {
    id: root
    property var notification
    property bool compact: false
    readonly property bool critical: notification?.urgency === NotificationUrgency.Critical
    implicitHeight: body.implicitHeight + 24
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
    onClicked: e => { if (e.button === Qt.LeftButton) Notifs.invokeDefault(notification); else Notifs.dismiss(notification) }

    Rectangle {
        anchors.fill: parent
        radius: Theme.radiusSm
        color: root.compact ? (root.containsMouse ? Theme.slate : Theme.graphite) : "transparent"
        Behavior on color { ColorAnimation { duration: Style.fast } }
    }
    Rectangle {   // hanko hairline for critical
        visible: root.critical
        width: 2; radius: 1; color: Theme.shu
        anchors { left: parent.left; top: parent.top; bottom: parent.bottom; topMargin: 8; bottomMargin: 8 }
    }

    Item {
        id: iconBox
        x: 12; y: 12; width: 20; height: 20
        // icons may arrive as a theme name, a file path, a file:// URL, or an
        // image://icon/ lookup of a file path (notify-send -i /path.png): files load directly
        function resolve(s) {
            if (!s) return ""
            if (s.startsWith("image://icon//")) s = s.slice("image://icon/".length)
            if (s.startsWith("/")) return "file://" + s
            if (s.includes("://")) return s
            return Quickshell.iconPath(s, true)
        }
        readonly property string src: resolve(root.notification?.image ?? "") || resolve(root.notification?.appIcon ?? "")
        IconImage { id: ic; anchors.fill: parent; source: iconBox.src; visible: false }
        MultiEffect { anchors.fill: ic; source: ic; saturation: -1; visible: iconBox.src !== "" }
        Icon { anchors.centerIn: parent; name: "bell"; size: 16; color: Theme.stone; visible: iconBox.src === "" }
    }

    Column {
        id: body
        anchors { left: iconBox.right; leftMargin: 12; right: parent.right; rightMargin: 12; top: parent.top; topMargin: 11 }
        spacing: 3
        Item {
            width: parent.width; height: sum.implicitHeight
            Label { id: sum; anchors { left: parent.left; right: meta.left; rightMargin: 8 }
                text: root.notification?.summary ?? ""; color: Theme.washi; font.weight: Font.Medium }
            Label { id: meta; anchors { right: parent.right; baseline: sum.baseline }
                text: (root.notification?.appName ?? "") + (root.compact ? "  ·  " + Notifs.ago(root.notification) : "")
                color: Theme.stone; font.pixelSize: Style.caption }
        }
        Label {
            width: parent.width
            text: root.notification?.body ?? ""
            visible: text.length > 0
            textFormat: Text.StyledText
            wrapMode: Text.Wrap
            maximumLineCount: root.compact ? 3 : 4
            color: Theme.silver
            font.pixelSize: Style.small
            lineHeight: 1.15
        }
        Row {
            visible: (root.notification?.actions?.length ?? 0) > 0
            spacing: 6; topPadding: 4
            Repeater {
                model: (root.notification?.actions ?? []).filter(a => a.identifier !== "default")
                TextButton { required property var modelData; text: modelData.text; tint: containsMouse ? Theme.washi : Theme.silver
                    onClicked: Notifs.invoke(root.notification, modelData) }
            }
        }
    }
}
