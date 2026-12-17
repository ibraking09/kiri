import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Notifications
import qs
import qs.components
import qs.services

// Top-right toasts under the bar. Input masked to the cards; hover pauses expiry.
PanelWindow {
    id: win
    anchors { top: true; right: true }
    margins { top: 8; right: 12 - Style.shadowPad }
    implicitWidth: 360 + Style.shadowPad * 2
    implicitHeight: Math.max(1, stack.implicitHeight + Style.shadowPad)
    exclusiveZone: 0
    color: "transparent"
    visible: Notifs.popups.length > 0
    WlrLayershell.namespace: "kiri-toast"
    WlrLayershell.layer: WlrLayer.Overlay
    mask: Region { item: stack }

    Column {
        id: stack
        x: Style.shadowPad
        width: 360
        spacing: 8
        Repeater {
            // ScriptModel keeps existing toasts when the list changes; a plain array
            // would rebuild them all, replaying their fade-in and restarting their timers
            model: ScriptModel { values: Notifs.popups }
            Glass {
                id: toast
                required property var modelData
                width: 360
                height: card.implicitHeight
                opacity: 0
                property real slide: 8
                transform: Translate { x: toast.slide }
                Component.onCompleted: { opacity = 1; slide = 0 }
                Behavior on opacity { NumberAnimation { duration: 200 } }
                Behavior on slide { NumberAnimation { duration: 200; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.kiri } }

                NotificationCard { id: card; width: parent.width; notification: toast.modelData }

                Timer {
                    interval: toast.modelData.expireTimeout > 0 ? toast.modelData.expireTimeout : 5000
                    running: !card.containsMouse && toast.modelData.urgency !== NotificationUrgency.Critical
                    onTriggered: Notifs.hidePopup(toast.modelData)
                }
                Connections { target: toast.modelData; function onClosed() { Notifs.hidePopup(toast.modelData) } }
            }
        }
    }
}
