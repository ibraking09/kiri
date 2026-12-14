pragma Singleton
import QtQuick
import Quickshell

// Which transient surface is open. Only one at a time — opening one closes the rest.
Singleton {
    id: ui
    property string sheet: ""          // "audio" | "network" | "calendar" | "notifications" | ""
    property real sheetAnchorX: 0      // centre x of the trigger, in screen coordinates
    property var trayMenu: null        // menu handle shown by the "tray" sheet
    property string trayTitle: ""
    function openTrayMenu(item, x) {
        if (sheet === "tray" && trayMenu === item.menu) { sheet = ""; return }
        closeAll()
        trayTitle = item.tooltipTitle || item.title || item.id
        trayMenu = item.menu
        sheetAnchorX = x
        sheet = "tray"
    }
    property bool launcher: false
    property string launcherMode: "apps"  // "apps" | "clipboard"
    property bool power: false
    property bool wallpaper: false
    property bool recording: false
    property var anchorX: ({})         // name → () => centre x, registered by the bar, for keyboard-opened sheets

    function closeAll() { sheet = ""; launcher = false; power = false; wallpaper = false }

    function toggleSheet(name, anchorX) {
        const open = sheet === name
        closeAll()
        if (!open) { sheetAnchorX = anchorX; sheet = name }
    }
    // start a GUI app in its own systemd scope (kiri-launch), so it isn't a child
    // of the shell: restarting or reloading the shell must never close apps
    function launch(argv, name, dir, term) {
        const a = [Quickshell.env("HOME") + "/.config/kiri/bin/kiri-launch", "--name", name || argv[0]]
        if (dir) a.push("--dir", dir)
        if (term) a.push("--term")
        Quickshell.execDetached(a.concat(["--"], argv))
    }
    function toggleNamed(name) {
        const a = anchorX[name]
        toggleSheet(name, typeof a === "function" ? a() : (a ?? 0))
    }
    function toggleLauncher(mode) {
        const open = launcher && launcherMode === mode
        closeAll()
        if (!open) { launcherMode = mode; launcher = true }
    }
    function togglePower()     { const o = power; closeAll(); power = !o }
    function toggleWallpaper() { const o = wallpaper; closeAll(); wallpaper = !o }
}
