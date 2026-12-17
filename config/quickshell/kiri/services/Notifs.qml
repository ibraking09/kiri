pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications
import Quickshell.Services.Pipewire

Singleton {
    id: root
    property bool dnd: false
    // While the screen is shared or recorded, nothing pops up, so it can't end up on
    // the call or in the clip; notifications still land in the list and light the bell.
    // A share is the portal's PipeWire video source, which exists only while a share
    // runs (Hyprland's "screencast" event is no use: grim screenshots fire it too).
    readonly property bool sharing: Pipewire.nodes.values.some(n => n.name === "xdg-desktop-portal-hyprland")
    readonly property bool onAir: Ui.recording || sharing
    onOnAirChanged: if (onAir) popups = popups.filter(p => p.urgency === NotificationUrgency.Critical)
    property int unread: 0
    property var popups: []                      // notifications currently shown as toasts
    // id → arrival time in ms (the spec has no timestamp); survives shell reloads
    // (JS objects cannot cross a reload's engine boundary, so it is kept as JSON)
    property var times: ({})
    PersistentProperties {
        id: kept
        reloadableId: "kiriNotifTimes"
        property string json: "{}"
        onLoaded: { try { root.times = Object.assign({}, root.times, JSON.parse(json)) } catch (e) {} }
    }
    readonly property var list: server.trackedNotifications.values

    function hidePopup(n) { popups = popups.filter(p => p !== n) }
    function dismiss(n) { hidePopup(n); n.dismiss() }
    // invoking an action on a non-resident notification closes it server-side;
    // dismissing it again afterwards would touch a destroyed object
    function invoke(n, a) {
        const resident = n.resident
        hidePopup(n)
        a.invoke()
        if (resident) n.dismiss()
    }
    function clearAll() { for (const n of list.slice()) n.dismiss(); popups = [] }
    function markRead() { unread = 0 }
    // ticks so "n min" labels stay current; ago() reads it to create the dependency
    property real now: Date.now()
    Timer { interval: 30000; running: true; repeat: true; onTriggered: root.now = Date.now() }
    function ago(n) {
        const t = root.times[n.id]; if (!t) return ""
        const m = Math.floor((root.now - t) / 60000)
        return m < 1 ? "now" : m < 60 ? m + " min" : Qt.formatTime(new Date(t), "HH:mm")
    }
    // Click on a notification: run the app's own "default" action (e.g. Discord
    // opens the channel), then bring the app's window forward ourselves: Wayland
    // apps can't raise themselves without an activation token, which this server
    // doesn't provide. Notifications from scripts (no app window) only run their action.
    function invokeDefault(n) {
        const a = n.actions.find(x => x.identifier === "default") ?? (n.actions.length === 1 ? n.actions[0] : null)
        const entry = n.desktopEntry ?? "", app = n.appName ?? ""
        if (entry || app) Quickshell.execDetached([Quickshell.env("HOME") + "/.config/kiri/bin/kiri-focus-app", entry, app])
        if (Ui.sheet === "notifications") Ui.sheet = ""
        if (a) invoke(n, a); else dismiss(n)
    }

    NotificationServer {
        id: server
        keepOnReload: true
        persistenceSupported: true
        actionsSupported: true
        imageSupported: true
        bodySupported: true
        bodyMarkupSupported: true
        bodyHyperlinksSupported: false
        onNotification: n => {
            n.tracked = true
            if (!root.times[n.id]) { root.times[n.id] = Date.now(); kept.json = JSON.stringify(root.times) }
            const id = n.id
            n.closed.connect(() => { delete root.times[id]; kept.json = JSON.stringify(root.times) })
            // carried over from before a shell reload: keep in the list, don't count or pop it again
            if (n.lastGeneration) return
            if (!Ui.sheet || Ui.sheet !== "notifications") root.unread++
            const critical = n.urgency === NotificationUrgency.Critical
            if (Ui.sheet === "notifications") return   // already looking at the list
            if ((!root.dnd && !root.onAir) || critical) root.popups = [n].concat(root.popups).slice(0, 3)
        }
    }

    // DND persists across shell restarts
    FileView {
        id: state
        path: Quickshell.statePath("notifications.json")
        printErrors: false
        watchChanges: false
        onLoaded: { try { root.dnd = JSON.parse(text()).dnd === true } catch (e) {} }
    }
    onDndChanged: state.setText(JSON.stringify({ dnd: dnd }))

    IpcHandler {
        target: "notifications"
        function toggle(): void { Ui.toggleNamed("notifications"); root.markRead() }
        function dnd(): void { root.dnd = !root.dnd }
        function clear(): void { root.clearAll() }
    }
}
