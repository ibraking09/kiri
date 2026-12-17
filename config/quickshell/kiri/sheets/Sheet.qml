import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import qs
import qs.components
import qs.services

// One popup style for everything that drops from the bar.
// Full-width transparent layer; input is masked to the card, so only the card
// is interactive and only the card is blurred (alpha below the layer rule's
// ignore_alpha is skipped).
PanelWindow {
    id: sheet
    required property string name
    property var barWindow
    property int cardWidth: 320
    property int openDuration: Style.normal  // fade + drop-in time when opening
    default property alias content: col.data
    readonly property bool open: Ui.sheet === name
    readonly property int pad: Style.shadowPad

    screen: barWindow ? barWindow.screen : null
    anchors { top: true; left: true; right: true }
    implicitHeight: card.height + 8 + pad
    exclusiveZone: 0
    color: "transparent"
    visible: open || card.opacity > 0.01
    WlrLayershell.namespace: "kiri-sheet"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    mask: Region { item: card }

    HyprlandFocusGrab {
        active: sheet.open
        windows: [sheet, sheet.barWindow]
        onCleared: if (sheet.open) Ui.sheet = ""
    }

    Item {
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: Ui.sheet = ""

        Glass {
            id: card
            width: sheet.cardWidth
            height: col.implicitHeight + Style.sheetPad * 2
            x: Math.round(Math.max(12, Math.min(sheet.width - width - 12, Ui.sheetAnchorX - width / 2)))
            y: sheet.open ? 8 : 2
            opacity: sheet.open ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: sheet.open ? sheet.openDuration : Style.fast } }
            Behavior on y { NumberAnimation { duration: sheet.openDuration; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.kiri } }

            Column {
                id: col
                x: Style.sheetPad; y: Style.sheetPad
                width: parent.width - Style.sheetPad * 2
                spacing: Style.s3
            }
        }
    }
}
