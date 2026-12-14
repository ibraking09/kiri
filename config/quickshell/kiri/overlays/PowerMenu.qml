import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io
import qs
import qs.components
import qs.services

// Session menu: scrim over blurred desktop, one quiet row of choices.
// Destructive actions need a second press. Keys: L S E R P, ←/→, Enter, Esc.
PanelWindow {
    id: pm
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    visible: Ui.power || scrim.opacity > 0.01
    WlrLayershell.namespace: "kiri-power"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: Ui.power ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    property int sel: 0
    property string armed: ""
    readonly property var items: [
        { key: "lock",    label: "Lock",      icon: "lock",    hot: Qt.Key_L, confirm: false, cmd: ["loginctl", "lock-session"] },
        { key: "suspend", label: "Suspend",   icon: "moon",    hot: Qt.Key_S, confirm: false, cmd: ["systemctl", "suspend"] },
        { key: "logout",  label: "Log out",   icon: "logout",  hot: Qt.Key_E, confirm: true,  cmd: ["hyprctl", "dispatch", "hl.dsp.exit()"] },
        { key: "reboot",  label: "Restart",   icon: "restart", hot: Qt.Key_R, confirm: true,  cmd: ["systemctl", "reboot"] },
        { key: "off",     label: "Shut down", icon: "power",   hot: Qt.Key_P, confirm: true,  cmd: ["systemctl", "poweroff"] }
    ]
    onVisibleChanged: if (visible) { sel = 0; armed = "" }

    function choose(i) {
        const it = items[i]; sel = i
        if (it.confirm && armed !== it.key) { armed = it.key; return }
        Ui.power = false
        Quickshell.execDetached(it.cmd)
    }

    Rectangle {
        id: scrim
        anchors.fill: parent
        color: Theme.scrim
        opacity: Ui.power ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Ui.power ? Style.slow : Style.normal } }
        MouseArea { anchors.fill: parent; onClicked: Ui.power = false }

        Item {
            anchors.fill: parent
            focus: Ui.power
            Keys.onPressed: e => {
                if (e.key === Qt.Key_Escape) Ui.power = false
                else if (e.key === Qt.Key_Left) { pm.sel = (pm.sel + 4) % 5; pm.armed = "" }
                else if (e.key === Qt.Key_Right || e.key === Qt.Key_Tab) { pm.sel = (pm.sel + 1) % 5; pm.armed = "" }
                else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) pm.choose(pm.sel)
                else { const i = pm.items.findIndex(x => x.hot === e.key); if (i >= 0) pm.choose(i) }
                e.accepted = true
            }
        }

        Row {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: Ui.power ? 0 : 8
            Behavior on anchors.verticalCenterOffset { NumberAnimation { duration: Style.slow; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.kiri } }
            spacing: 12
            Repeater {
                model: pm.items
                MouseArea {
                    id: opt
                    required property var modelData
                    required property int index
                    readonly property bool current: pm.sel === index
                    readonly property bool isArmed: pm.armed === modelData.key
                    width: 112; height: 112
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: { if (pm.sel !== index) pm.armed = ""; pm.sel = index }
                    onClicked: pm.choose(index)
                    Glass {
                        anchors.fill: parent
                        radius: Theme.radiusLg
                        tint: opt.current ? Qt.rgba(0.149, 0.153, 0.169, 0.88) : Theme.glass
                    }
                    Column {
                        anchors.centerIn: parent
                        spacing: 14
                        Icon { anchors.horizontalCenter: parent.horizontalCenter; name: opt.modelData.icon; size: 24; stroke: 1.4
                            color: opt.isArmed ? Theme.shu : opt.current ? Theme.washi : Theme.silver }
                        Caption { anchors.horizontalCenter: parent.horizontalCenter
                            text: opt.isArmed ? "Press again" : opt.modelData.label
                            color: opt.isArmed ? Theme.shu : opt.current ? Theme.washi : Theme.stone }
                    }
                }
            }
        }

        Label {
            anchors { horizontalCenter: parent.horizontalCenter; top: parent.verticalCenter; topMargin: 96 }
            text: "L  lock  ·  S  suspend  ·  E  log out  ·  R  restart  ·  P  shut down  ·  Esc  close"
            color: Theme.ash; font.pixelSize: Style.caption; font.letterSpacing: 0.4
        }
    }

    IpcHandler { target: "power"; function toggle(): void { Ui.togglePower() } }
}
