import QtQuick
import Quickshell
import Quickshell.Networking
import qs
import qs.components
import qs.services

Sheet {
    id: ns
    name: "network"
    cardWidth: 320

    // keep the Wi-Fi list fresh only while visible
    Binding { target: Net.wifi; property: "scannerEnabled"; value: ns.open; when: Net.wifi !== null }

    // status
    Item {
        width: parent.width; height: 36
        Icon { id: si; anchors.verticalCenter: parent.verticalCenter; name: Net.icon; size: 18
            color: Net.online ? Theme.washi : Theme.stone }
        Column {
            anchors { left: si.right; leftMargin: 12; verticalCenter: parent.verticalCenter }
            Label { text: Net.summary; color: Theme.washi }
            Label { font.pixelSize: Style.small; color: Theme.stone
                text: Net.wiredUp ? ((Net.wired.linkSpeed > 0 ? Net.wired.linkSpeed + " Mb/s · " : "") + "Connected")
                    : Net.wifiActive ? Math.round(Net.wifiStrength * 100) + " % signal" : "No connection" }
        }
    }

    // wi-fi
    Hairline { width: parent.width; visible: Net.wifi !== null }
    Item {
        visible: Net.wifi !== null
        width: parent.width; height: 20
        Caption { anchors.verticalCenter: parent.verticalCenter; text: "Wi-Fi" }
        Toggle { anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            checked: Networking.wifiEnabled; onToggled: Networking.wifiEnabled = !Networking.wifiEnabled }
    }
    Column {
        visible: Net.wifi !== null && Networking.wifiEnabled
        width: parent.width; spacing: 2
        Repeater {
            model: Net.wifi ? Net.wifi.networks.values.slice().sort((a, b) => b.connected - a.connected || b.signalStrength - a.signalStrength).slice(0, 7) : []
            ListRow {
                required property var modelData
                width: parent.width; height: 30
                selected: modelData.connected
                onClicked: {
                    if (modelData.connected) modelData.disconnect()
                    else if (modelData.known || modelData.security === WifiSecurityType.Open) modelData.connect()
                    else { Ui.sheet = ""; Ui.launch(["kitty", "--class", "kiri-float", "-e", "nmtui-connect", modelData.name], "nmtui") }
                }
                Icon { id: wi; anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter }
                    size: 14
                    name: modelData.signalStrength > 0.75 ? "wifi-3" : modelData.signalStrength > 0.5 ? "wifi-2" : modelData.signalStrength > 0.25 ? "wifi-1" : "wifi-0"
                    color: modelData.connected ? Theme.washi : Theme.stone }
                Label { anchors { left: wi.right; leftMargin: 10; right: lk.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
                    text: modelData.name; font.pixelSize: Style.small; color: modelData.connected ? Theme.washi : Theme.silver }
                Icon { id: lk; anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                    size: 12
                    name: "lock"; color: Theme.ash; visible: modelData.security !== WifiSecurityType.Open }
            }
        }
    }

    // bluetooth
    Hairline { width: parent.width; visible: Net.bt !== null }
    Item {
        visible: Net.bt !== null
        width: parent.width; height: 20
        Caption { anchors.verticalCenter: parent.verticalCenter; text: "Bluetooth" }
        Toggle { anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            checked: Net.btOn; onToggled: Net.bt.enabled = !Net.bt.enabled }
    }
    Column {
        visible: Net.btOn
        width: parent.width; spacing: 2
        Repeater {
            model: Net.btDevices
            ListRow {
                required property var modelData
                width: parent.width; height: 30
                selected: modelData.connected
                onClicked: modelData.connected ? modelData.disconnect() : modelData.connect()
                Icon { id: bi; anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter }
                    size: 14
                    name: "bluetooth"; color: modelData.connected ? Theme.washi : Theme.stone }
                Label { anchors { left: bi.right; leftMargin: 10; right: bat.left; rightMargin: 8; verticalCenter: parent.verticalCenter }
                    text: modelData.name || modelData.deviceName; font.pixelSize: Style.small
                    color: modelData.connected ? Theme.washi : Theme.silver }
                Label { id: bat; anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                    visible: modelData.batteryAvailable; font.pixelSize: Style.small
                    text: Math.round(modelData.battery * 100) + " %"
                    color: modelData.battery < 0.2 ? Theme.kogane : Theme.stone }
            }
        }
        Label { visible: Net.btDevices.length === 0; text: "No paired devices"; color: Theme.stone; font.pixelSize: Style.small
            leftPadding: 8; height: 24; verticalAlignment: Text.AlignVCenter }
    }

    Item {
        width: parent.width; height: 24
        TextButton { anchors.right: parent.right; text: "Network settings…"
            onClicked: { Ui.sheet = ""; Ui.launch(["nm-connection-editor"]) }
            visible: false }
        TextButton { anchors.right: parent.right; text: "Advanced…"
            onClicked: { Ui.sheet = ""; Ui.launch(["kitty", "--class", "kiri-float", "-e", "nmtui"], "nmtui") } }
    }
}
