import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.SystemTray
import qs
import qs.components
import qs.services

// Full-width lintel: glass, a single hairline beneath, nothing rounded.
PanelWindow {
    id: bar
    required property var modelData
    screen: modelData
    anchors { top: true; left: true; right: true }
    implicitHeight: Theme.barHeight
    color: "transparent"
    WlrLayershell.namespace: "kiri-bar"
    WlrLayershell.layer: WlrLayer.Top

    Rectangle { anchors.fill: parent; color: Theme.glass }
    Rectangle { anchors { left: parent.left; right: parent.right; bottom: parent.bottom } height: 1; color: Theme.hairline }

    // left: ensō · workspaces
    Row {
        anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter }
        spacing: 14
        Enso { anchors.verticalCenter: parent.verticalCenter }
        Workspaces { anchors.verticalCenter: parent.verticalCenter }
    }

    // centre: time
    Clock { anchors.centerIn: parent; barWindow: bar }

    // right: recording · tray · audio · network · notifications · power
    Row {
        id: right
        anchors { right: parent.right; rightMargin: 10; verticalCenter: parent.verticalCenter }
        spacing: 4

        IconButton {
            visible: Ui.recording
            icon: "record"; tint: Theme.shu
            onClicked: Quickshell.execDetached([Quickshell.env("HOME") + "/.config/kiri/bin/kiri-record", "stop"])
        }
        Tray { barWindow: bar; anchors.verticalCenter: parent.verticalCenter }
        Item { width: SystemTray.items.values.length > 0 ? 8 : 0; height: 1 }

        StatusButton { name: "audio"; icon: Audio.icon
            onWheel: e => Audio.nudge(e.angleDelta.y > 0 ? 0.05 : -0.05)
            action: e => { if (e.button === Qt.MiddleButton) Audio.toggleMute(); else open() } }
        StatusButton { name: "network"; icon: Net.icon
            tint: !Net.online ? Theme.stone : (containsMouse || active ? Theme.washi : Theme.silver) }
        StatusButton { name: "notifications"; icon: Notifs.dnd ? "bell-off" : "bell"; dot: Notifs.unread > 0
            action: e => { open(); Notifs.markRead() } }
        IconButton { icon: "power"; active: Ui.power; onClicked: Ui.togglePower() }
    }

    component StatusButton: IconButton {
        id: sb
        property string name
        active: Ui.sheet === name
        function centre() { return bar.itemPosition(sb).x + width / 2 }
        property var action: null
        function open() { Ui.toggleSheet(name, centre()) }
        onClicked: e => action ? action(e) : open()
        // registered as a function: positions are only final after the row is anchored
        Component.onCompleted: Ui.anchorX[name] = () => sb.centre()
    }
}
