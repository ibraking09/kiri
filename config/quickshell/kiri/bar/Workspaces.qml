import QtQuick
import Quickshell.Hyprland
import qs
import qs.components

// 一 二 三 四 — mincho numerals. Active: washi, semibold, with a dot that glides beneath.
Item {
    id: root
    readonly property var glyphs: ["一", "二", "三", "四"]
    readonly property int activeId: Hyprland.focusedWorkspace?.id ?? 1
    implicitWidth: row.implicitWidth
    implicitHeight: 32

    function wsFor(id) { return Hyprland.workspaces.values.find(w => w.id === id) }

    Row {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        spacing: 4
        Repeater {
            model: 4
            MouseArea {
                id: cell
                required property int index
                readonly property int wsId: index + 1
                readonly property var ws: root.wsFor(wsId)
                readonly property bool active: root.activeId === wsId
                readonly property bool occupied: (ws?.toplevels?.values?.length ?? 0) > 0
                readonly property bool urgent: ws?.urgent ?? false
                width: 26; height: 32
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Hyprland.dispatch("hl.dsp.focus({ workspace = " + wsId + " })")

                Text {
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: -1
                    text: root.glyphs[cell.index]
                    font.family: Theme.fontJp
                    font.pixelSize: 15
                    font.weight: cell.active ? Font.DemiBold : Font.Medium
                    renderType: Text.NativeRendering
                    color: cell.active || cell.containsMouse ? Theme.washi
                         : cell.occupied ? Theme.silver
                         : Qt.alpha(Theme.stone, 0.85)
                    Behavior on color { ColorAnimation { duration: Style.normal } }
                }
                Rectangle {   // urgent: hanko dot
                    visible: cell.urgent && !cell.active
                    width: 3; height: 3; radius: 1.5
                    color: Theme.shu
                    anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 4.5 }
                }
            }
        }
    }
    // gliding indicator — a dot, not a line (a line under 一 would read as 二)
    Rectangle {
        width: 3; height: 3; radius: 1.5
        color: Theme.washi
        y: root.height - 6
        x: row.x + (root.activeId - 1) * (26 + row.spacing) + (26 - width) / 2
        visible: root.activeId >= 1 && root.activeId <= 4
        Behavior on x { NumberAnimation { duration: Style.slow; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.kiri } }
    }
    // scroll to cycle
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.NoButton
        onWheel: e => {
            const next = Math.max(1, Math.min(4, root.activeId + (e.angleDelta.y < 0 ? 1 : -1)))
            // focusing the current workspace would bounce back (workspace_back_and_forth)
            if (next !== root.activeId) Hyprland.dispatch("hl.dsp.focus({ workspace = " + next + " })")
        }
    }
}
