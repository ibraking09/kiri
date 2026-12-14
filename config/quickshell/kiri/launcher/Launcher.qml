import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Hyprland
import Quickshell.Io
import qs
import qs.components
import qs.services

// Apps and clipboard in one quiet list.
// Type to filter · ↑/↓ or Ctrl+J/K · Enter · Tab switches mode · Esc closes.
// Clipboard: Delete removes the selected entry.
PanelWindow {
    id: lw
    anchors { top: true; left: true; right: true; bottom: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    visible: Ui.launcher || card.opacity > 0.01
    WlrLayershell.namespace: "kiri-launcher"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: Ui.launcher ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    mask: Region { item: Ui.launcher ? catcher : card }

    readonly property bool clip: Ui.launcherMode === "clipboard"
    property string query: ""
    property var results: []
    property int sel: 0
    property var usage: ({})

    // apps hidden from the launcher: ~/.config/kiri/launcher-hidden, one desktop id per line
    property var hidden: []
    FileView {
        path: Quickshell.env("HOME") + "/.config/kiri/launcher-hidden"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: { lw.hidden = text().split("\n").map(l => l.trim()).filter(l => l && !l.startsWith("#")); if (!lw.clip) lw.refresh() }
    }

    // launch counts, for ranking
    FileView {
        id: usageFile
        path: Quickshell.statePath("launcher-usage.json")
        printErrors: false
        onLoaded: { try { lw.usage = JSON.parse(text()) } catch (e) { lw.usage = {} } }
    }

    function score(e, q) {
        if (!q) return 1
        const name = e.name.toLowerCase(), gen = (e.genericName || "").toLowerCase(), kw = (e.keywords || []).join(" ").toLowerCase()
        if (name.startsWith(q)) return 100 - name.length * 0.1
        if (name.split(/[\s-]/).some(w => w.startsWith(q))) return 80
        if (name.includes(q)) return 60
        if (gen.includes(q) || kw.includes(q)) return 40
        // subsequence
        let i = 0
        for (const c of name) if (c === q[i]) i++
        return i === q.length ? 20 : 0
    }
    function refresh() {
        const q = query.trim().toLowerCase()
        if (clip) {
            results = Clip.entries.filter(x => !q || x.text.toLowerCase().includes(q)).slice(0, 50)
        } else if (!q) {
            results = []          // apps: nothing suggested until you type, just the search line
        } else {
            const apps = DesktopEntries.applications.values.filter(e => !e.noDisplay && !lw.hidden.includes(e.id))
            results = apps.map(e => ({ e: e, s: score(e, q) + Math.min(30, (usage[e.id] || 0) * 2) * (q ? 0.3 : 1) }))
                          .filter(x => x.s > (q ? 1 : 0))
                          .sort((a, b) => b.s - a.s || a.e.name.localeCompare(b.e.name))
                          .slice(0, 50).map(x => x.e)
        }
        sel = 0
        mouseAt = null
    }
    // The mouse selects only when it really moves: rows rebuilt or scrolled under a still
    // pointer also send hover events, which would override the best match for what was typed.
    property var mouseAt: null      // where the pointer rested, in window coordinates
    function hover(row, x, y, i) {
        const p = row.mapToItem(catcher, x, y)
        if (mouseAt && Math.abs(p.x - mouseAt.x) < 3 && Math.abs(p.y - mouseAt.y) < 3) return
        if (mouseAt) sel = i
        mouseAt = p
    }
    function activate(i) {
        const r = results[i]; if (!r) return
        if (clip) Clip.copy(r)
        else {
            usage[r.id] = (usage[r.id] || 0) + 1
            usageFile.setText(JSON.stringify(usage))
            Ui.launch([r.execString], r.id, r.workingDirectory, r.runInTerminal)
        }
        Ui.launcher = false
    }
    onQueryChanged: refresh()
    onClipChanged: { query = ""; if (clip) Clip.refresh(); refresh() }
    Connections { target: Clip; function onEntriesChanged() { if (lw.clip) lw.refresh() } }
    // desktop entries load asynchronously (and change on install/uninstall)
    Connections { target: DesktopEntries.applications; function onValuesChanged() { if (!lw.clip) lw.refresh() } }
    Connections {
        target: Ui
        function onLauncherChanged() {
            if (Ui.launcher) { lw.query = ""; input.text = ""; if (lw.clip) Clip.refresh(); lw.refresh(); input.forceActiveFocus() }
        }
    }

    // click outside closes
    MouseArea { id: catcher; anchors.fill: parent; onClicked: Ui.launcher = false }

    Glass {
        id: card
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.round(lw.height * 0.22) + (Ui.launcher ? 0 : -8)
        width: 600
        height: 64 + (lw.results.length ? Math.min(7, lw.results.length) * 44 + 12 + 30 : 0)
        radius: Theme.radiusLg
        opacity: Ui.launcher ? 1 : 0
        scale: Ui.launcher ? 1 : 0.98
        Behavior on opacity { NumberAnimation { duration: Ui.launcher ? 160 : Style.fast } }
        Behavior on scale { NumberAnimation { duration: 160; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.kiri } }
        Behavior on y { NumberAnimation { duration: 160; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.kiri } }
        Behavior on height { NumberAnimation { duration: Style.fast; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.kiri } }
        MouseArea { anchors.fill: parent }   // swallow clicks inside

        // search line
        Item {
            id: searchRow
            anchors { left: parent.left; right: parent.right; top: parent.top }
            height: 64
            Icon { id: mark; anchors { left: parent.left; leftMargin: 22; verticalCenter: parent.verticalCenter }
                name: lw.clip ? "clipboard" : "enso"; size: 20; color: Theme.silver }
            TextInput {
                id: input
                anchors { left: mark.right; leftMargin: 14; right: mode.left; rightMargin: 12; verticalCenter: parent.verticalCenter }
                color: Theme.washi
                selectionColor: Theme.slate
                selectedTextColor: Theme.washi
                font.family: Theme.fontUi
                font.pixelSize: Style.search
                font.weight: Font.Light
                clip: true
                onTextChanged: lw.query = text
                Text {
                    anchors.fill: parent; verticalAlignment: Text.AlignVCenter
                    visible: !input.text
                    text: lw.clip ? "search clipboard" : "search"
                    color: Theme.ash; font: input.font
                }
                Keys.onPressed: e => {
                    const n = lw.results.length
                    const ctrl = e.modifiers & Qt.ControlModifier
                    if (e.key === Qt.Key_Escape) Ui.launcher = false
                    else if (e.key === Qt.Key_Down || (ctrl && e.key === Qt.Key_J)) lw.sel = Math.min(n - 1, lw.sel + 1)
                    else if (e.key === Qt.Key_Up || (ctrl && e.key === Qt.Key_K)) lw.sel = Math.max(0, lw.sel - 1)
                    else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) lw.activate(lw.sel)
                    else if (e.key === Qt.Key_Tab || e.key === Qt.Key_Backtab) Ui.launcherMode = lw.clip ? "apps" : "clipboard"
                    else if (e.key === Qt.Key_Delete && lw.clip && lw.results[lw.sel]) Clip.remove(lw.results[lw.sel])
                    else return
                    e.accepted = true
                }
            }
            Caption { id: mode; anchors { right: parent.right; rightMargin: 22; verticalCenter: parent.verticalCenter }
                text: lw.clip ? "clipboard" : "apps"; color: Theme.ash }
        }
        Hairline { anchors { left: parent.left; right: parent.right; top: searchRow.bottom } visible: lw.results.length > 0 }

        ListView {
            id: list
            anchors { left: parent.left; right: parent.right; top: searchRow.bottom; topMargin: 6; leftMargin: 8; rightMargin: 8 }
            height: Math.min(7, lw.results.length) * 44
            model: lw.results
            currentIndex: lw.sel
            clip: true
            interactive: lw.results.length > 7
            highlightMoveDuration: 0
            boundsBehavior: Flickable.StopAtBounds
            delegate: ListRow {
                id: row
                required property var modelData
                required property int index
                width: list.width; height: 44
                selected: index === lw.sel
                onEntered: lw.hover(row, mouseX, mouseY, index)
                onPositionChanged: e => lw.hover(row, e.x, e.y, index)
                onClicked: lw.activate(index)

                // app icon — ink at rest, colour when selected
                Item {
                    id: ib
                    visible: !lw.clip
                    anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter }
                    width: 24; height: 24
                    IconImage { id: aimg; anchors.fill: parent; source: lw.clip ? "" : Quickshell.iconPath(row.modelData.icon || "", "application-x-executable"); visible: false }
                    MultiEffect { anchors.fill: aimg; source: aimg; saturation: row.selected ? 0 : -1
                        Behavior on saturation { NumberAnimation { duration: Style.normal } } }
                }
                // clipboard image thumb
                ClippingRectangle {
                    visible: lw.clip && row.modelData.image === true
                    anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter }
                    width: 48; height: 32; radius: 3; color: Theme.graphite
                    Image { anchors.fill: parent; fillMode: Image.PreserveAspectCrop; asynchronous: true
                        source: lw.clip && row.modelData.image ? Clip.thumb(row.modelData) : "" }
                }
                Column {
                    anchors { left: parent.left; leftMargin: lw.clip ? (row.modelData.image ? 72 : 14) : 48; right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
                    spacing: 1
                    Label { width: parent.width; color: Theme.washi
                        text: lw.clip ? row.modelData.text.replace(/\s+/g, " ") : row.modelData.name }
                    Label { width: parent.width; color: Theme.stone; font.pixelSize: Style.small
                        visible: !lw.clip && text.length > 0
                        text: lw.clip ? "" : (row.modelData.genericName || row.modelData.comment || "") }
                }
            }
        }

        Label {
            visible: lw.results.length > 0     // hints only with a list; the empty launcher is just the search line
            anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 9 }
            font.pixelSize: Style.caption; color: Theme.ash
            text: lw.clip ? "enter copy  ·  del remove  ·  tab apps  ·  esc close"
                          : "enter open  ·  tab clipboard  ·  esc close"
        }
    }

    IpcHandler { target: "launcher";  function toggle(): void { Ui.toggleLauncher("apps") } }
    IpcHandler { target: "clipboard"; function toggle(): void { Ui.toggleLauncher("clipboard") } }
}
