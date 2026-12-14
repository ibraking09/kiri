import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Io

// Frozen screen for screenshots: kiri-screenshot captures the whole layout first,
// shows it here as a still image, runs slurp on top, then crops the same capture,
// so the picture can't change while a region is being chosen.
//   qs -c kiri ipc call freeze start <png>  ·  qs -c kiri ipc call freeze stop
Scope {
    id: root
    property string source: ""

    // the whole layout in logical coordinates (the capture covers exactly this)
    readonly property real minX: Math.min(...Quickshell.screens.map(s => s.x))
    readonly property real minY: Math.min(...Quickshell.screens.map(s => s.y))
    readonly property real layoutW: Math.max(...Quickshell.screens.map(s => s.x + s.width)) - minX
    readonly property real layoutH: Math.max(...Quickshell.screens.map(s => s.y + s.height)) - minY

    Variants {
        model: Quickshell.screens
        PanelWindow {
            id: win
            required property var modelData
            screen: modelData
            anchors { top: true; bottom: true; left: true; right: true }
            exclusiveZone: -1                       // cover the bar too
            color: "black"
            visible: root.source !== "" && shot.status === Image.Ready
            WlrLayershell.namespace: "kiri-freeze"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            mask: Region {}                         // slurp, above it, takes all input

            Image {
                id: shot
                x: root.minX - win.modelData.x
                y: root.minY - win.modelData.y
                width: root.layoutW
                height: root.layoutH
                source: root.source === "" ? "" : "file://" + root.source
                asynchronous: false
                cache: false
                smooth: false
            }
        }
    }

    IpcHandler {
        target: "freeze"
        function start(path: string): void { root.source = path }
        function stop(): void { root.source = "" }
    }
}
