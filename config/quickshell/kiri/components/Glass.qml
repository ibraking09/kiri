import QtQuick
import QtQuick.Effects
import qs

// Floating glass card: tinted charcoal, hairline border, brighter top edge, soft shadow.
// Hyprland blurs what's behind it (layer rule kiri-* with ignore_alpha).
Item {
    id: root
    property real radius: Theme.radiusMd
    property color tint: Theme.glassStrong
    default property alias content: inner.data

    RectangularShadow {
        anchors.fill: bg
        radius: root.radius
        offset.y: 6
        blur: 22
        spread: 0
        color: Qt.rgba(0, 0, 0, 0.32)
    }
    Rectangle {
        id: bg
        anchors.fill: parent
        radius: root.radius
        color: root.tint
        border.width: 1
        border.color: Theme.hairline
    }
    // top-edge highlight (light catching the glass)
    Rectangle {
        anchors { top: bg.top; left: bg.left; right: bg.right; leftMargin: root.radius; rightMargin: root.radius }
        height: 1
        color: Theme.hairlineHi
    }
    Item { id: inner; anchors.fill: parent }
}
