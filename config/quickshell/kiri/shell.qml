//@ pragma UseQApplication
import QtQuick
import Quickshell
import Quickshell.Io
import qs
import qs.bar
import qs.sheets
import qs.overlays
import qs.launcher
import qs.services

// 霧 KIRI shell entry point.
ShellRoot {
    Variants {
        model: Quickshell.screens
        Scope {
            id: scope
            required property var modelData
            Bar { id: bar; modelData: scope.modelData }
            AudioSheet { barWindow: bar }
            NetworkSheet { barWindow: bar }
            CalendarSheet { barWindow: bar }
            NotificationSheet { barWindow: bar }
            TraySheet { barWindow: bar }
        }
    }
    Toasts {}
    Osd {}
    Launcher {}
    PowerMenu {}
    WallpaperPicker {}
    Freeze {}

    IpcHandler {
        target: "recording"
        function set(on: bool): void { Ui.recording = on }
    }
    IpcHandler {
        target: "sheet"
        function toggle(name: string): void { Ui.toggleNamed(name) }
        function close(): void { Ui.closeAll() }
    }
    // force the Notifs singleton (and its NotificationServer) to exist at startup
    property var _n: Notifs.dnd
}
