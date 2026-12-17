import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Widgets
import qs
import qs.components
import qs.services

// Tray item menus (right-click), drawn by the shell in the sheet style instead of
// Qt's generic popup menu. Submenus open in place, with a back row.
Sheet {
    id: root
    name: "tray"
    cardWidth: 260
    openDuration: Style.fast  // right-click menus should feel instant

    // stack of menu handles: [root menu, submenu, …]
    property var stack: []
    readonly property var current: stack.length ? stack[stack.length - 1] : null
    Connections {
        target: Ui
        function onTrayMenuChanged() { root.stack = Ui.trayMenu ? [Ui.trayMenu] : [] }
        function onSheetChanged() { if (Ui.sheet !== "tray") root.stack = Ui.trayMenu ? [Ui.trayMenu] : [] }
    }

    // DBusMenu labels carry "_" access-key markers ("_Quit"; "__" is a literal underscore)
    function clean(t) { return (t ?? "").replace(/__/g, "\u0000").replace(/_/g, "").replace(/\u0000/g, "_") }

    QsMenuOpener { id: opener; menu: root.current }

    Caption { text: root.stack.length > 1 ? root.clean(root.current?.text) : Ui.trayTitle; width: parent.width; visible: text !== "" }

    Column {
        width: parent.width
        spacing: 1

        // back to the parent menu
        ListRow {
            visible: root.stack.length > 1
            width: parent.width
            onClicked: root.stack = root.stack.slice(0, -1)
            Icon { name: "chev-l"; size: 14; color: Theme.stone; anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter } }
            Label { text: "Back"; color: Theme.stone; anchors { left: parent.left; leftMargin: 30; verticalCenter: parent.verticalCenter } }
        }
        Hairline { visible: root.stack.length > 1; width: parent.width; opacity: 0.8 }

        Repeater {
            model: opener.children
            delegate: Item {
                id: entry
                required property var modelData
                readonly property bool sep: modelData.isSeparator
                readonly property bool on: modelData.enabled
                readonly property bool checkable: modelData.buttonType !== QsMenuButtonType.None
                readonly property bool checked: modelData.checkState === Qt.Checked
                width: parent.width
                height: sep ? 9 : Style.rowHeight

                Hairline { visible: entry.sep; width: parent.width; anchors.verticalCenter: parent.verticalCenter }

                ListRow {
                    visible: !entry.sep
                    anchors.fill: parent
                    enabled: entry.on
                    cursorShape: entry.on ? Qt.PointingHandCursor : Qt.ArrowCursor
                    onClicked: {
                        if (entry.modelData.hasChildren) { root.stack = root.stack.concat([entry.modelData]); return }
                        entry.modelData.triggered()
                        Ui.sheet = ""
                    }

                    // check / radio state, or the item's own icon (desaturated like the tray)
                    Item {
                        id: lead
                        width: 16; height: 16
                        anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter }
                        Icon { visible: entry.checkable && entry.checked && entry.modelData.buttonType === QsMenuButtonType.CheckBox
                            anchors.centerIn: parent; name: "check"; size: 14; color: Theme.washi }
                        Rectangle { visible: entry.checkable && entry.modelData.buttonType === QsMenuButtonType.RadioButton
                            anchors.centerIn: parent; width: 8; height: 8; radius: 4
                            color: entry.checked ? Theme.washi : "transparent"; border.width: 1; border.color: entry.checked ? Theme.washi : Theme.ash }
                        IconImage { id: ic; visible: false; anchors.fill: parent
                            source: !entry.checkable && entry.modelData.icon ? entry.modelData.icon : "" }
                        MultiEffect { anchors.fill: ic; source: ic; saturation: -1; opacity: entry.on ? 0.9 : 0.4; visible: ic.source != "" }
                    }
                    readonly property bool hasLead: entry.checkable || ic.source != ""
                    Label {
                        anchors { left: parent.left; leftMargin: parent.hasLead ? 32 : 10; right: chev.left; rightMargin: 6; verticalCenter: parent.verticalCenter }
                        text: root.clean(entry.modelData.text)
                        color: !entry.on ? Theme.ash : parent.containsMouse ? Theme.washi : Theme.silver
                    }
                    Icon { id: chev; visible: entry.modelData.hasChildren; name: "chev-r"; size: 12; color: Theme.stone
                        anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter } }
                }
            }
        }
    }
}
