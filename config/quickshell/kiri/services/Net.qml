pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Networking
import Quickshell.Bluetooth

Singleton {
    id: root
    readonly property var devices: Networking.devices.values
    readonly property var wired: devices.find(d => d.type === DeviceType.Wired) ?? null
    readonly property var wifi: devices.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property bool wiredUp: wired?.connected ?? false
    readonly property var wifiActive: wifi ? wifi.networks.values.find(n => n.connected) ?? null : null
    readonly property real wifiStrength: wifiActive?.signalStrength ?? 0
    readonly property bool online: Networking.connectivity === NetworkConnectivity.Full || wiredUp || wifiActive !== null

    readonly property var bt: Bluetooth.defaultAdapter
    readonly property bool btOn: bt?.enabled ?? false
    readonly property var btDevices: bt ? bt.devices.values.filter(d => d.paired || d.connected) : []
    readonly property bool btConnected: btDevices.some(d => d.connected)

    readonly property string icon: wiredUp ? "ethernet"
        : wifiActive ? (wifiStrength > 0.75 ? "wifi-3" : wifiStrength > 0.5 ? "wifi-2" : wifiStrength > 0.25 ? "wifi-1" : "wifi-0")
        : "wifi-off"
    readonly property string summary: wiredUp ? "Wired" : wifiActive ? wifiActive.name : "Offline"
}
