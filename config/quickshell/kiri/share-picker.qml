//@ pragma UseQApplication
import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Widgets
import qs
import qs.components

// 霧 KIRI — screen-share picker for xdg-desktop-portal-hyprland.
// Started by config/kiri/bin/kiri-share-picker (screencopy:custom_picker_binary).
// Protocol (xdph 1.5): the portal passes windows/outputs in XDPH_*_SHARING_LIST and
// reads one line "[SELECTION]<r?>/<screen:NAME | window:HANDLE | workspace-id:ID>"
// from stdout; the wrapper prints what this writes to $KIRI_SHARE_OUT. Writing
// nothing cancels.
ShellRoot {
    id: root

    // ---------------------------------------------------------------- input
    // outputs: "<len>:<name>:<x>:<y>:<w>:<h>;" repeated (the length prefix guards odd names)
    readonly property var outputs: {
        const s = Quickshell.env("XDPH_OUTPUT_SHARING_LIST") ?? "", out = []
        let i = 0
        while (i < s.length) {
            const c = s.indexOf(":", i); if (c < 0) break
            const len = parseInt(s.slice(i, c)), name = s.substr(c + 1, len)
            const rest = s.slice(c + 2 + len), end = rest.indexOf(";")
            const [x, y, w, h] = rest.slice(0, end).split(":").map(Number)
            out.push({ name, x, y, w, h })
            i = c + 2 + len + end + 1
        }
        return out
    }
    // windows: "<handle>[HC>]<class>[HT>]<title>[HE>]<hyprland address>[HA>]" repeated
    readonly property var windows: (Quickshell.env("XDPH_WINDOW_SHARING_LIST") ?? "").split("[HA>]").filter(e => e.includes("[HC>]")).map(e => {
        const [handle, r1] = e.split("[HC>]"), [cls, r2] = r1.split("[HT>]"), [title, addr] = r2.split("[HE>]")
        return { handle, cls, title, addr: Number(addr) }
    })
    // workspaces (v3): "<id>[HN>]<len>:<name>[HM>]<n>:<len>:<output>…[HE>]" repeated
    readonly property var workspaces: (Quickshell.env("XDPH_WORKSPACE_SHARING_LIST_V3") ?? "").split("[HE>]").filter(e => e.includes("[HN>]")).map(e => {
        const [id, rest] = e.split("[HN>]"), named = rest.split("[HM>]")[0], c = named.indexOf(":")
        return { id, name: named.slice(c + 1, c + 1 + parseInt(named.slice(0, c))) }
    })
    readonly property var wsNames: ({ "1": ["一", "Browsing"], "2": ["二", "Messaging"], "3": ["三", "Gaming"], "4": ["四", "Misc"] })
    readonly property bool allowTokenDefault: Quickshell.env("KIRI_SHARE_ALLOW_TOKEN") === "1"

    // ---------------------------------------------------------------- state
    property string tab: Quickshell.env("KIRI_SHARE_TAB") || "screens"   // screens | windows | workspaces
    property string sel: ""                 // "screen:DP-1" | "window:123" | "workspace-id:2"
    property bool remember: allowTokenDefault
    property bool done: false

    FileView { id: out; path: Quickshell.env("KIRI_SHARE_OUT") ?? ""; blockWrites: true; atomicWrites: false }
    function finish(selection) {
        if (done) return
        done = true
        if (selection && out.path) out.setText("[SELECTION]" + (remember ? "r" : "") + "/" + selection + "\n")
        Qt.quit()
    }
    function share() { if (sel) finish(sel) }
    // test hook: KIRI_SHARE_AUTO="window:123" selects that after 1.5 s, then shares
    Timer { running: (Quickshell.env("KIRI_SHARE_AUTO") ?? "") !== ""; interval: 1500
        onTriggered: { root.sel = Quickshell.env("KIRI_SHARE_AUTO"); autoShare.start() } }
    Timer { id: autoShare; interval: 700; onTriggered: root.share() }

    // live capture source for a portal window: match the Hyprland address, else class + title
    function toplevelFor(w) {
        const hl = Hyprland.toplevels.values.find(t => parseInt((t.address ?? "").replace(/^0x/, ""), 16) === w.addr)
        if (hl?.wayland) return hl.wayland
        return ToplevelManager.toplevels.values.find(t => t.appId === w.cls && t.title === w.title) ?? null
    }
    function iconFor(cls) {
        const e = DesktopEntries.heuristicLookup(cls)
        return Quickshell.iconPath(e?.icon || cls.toLowerCase(), "application-x-executable")
    }

    function appsOn(wsName) {
        return Hyprland.toplevels.values.filter(t => t.workspace && t.workspace.name === wsName).map(t => t.wayland?.appId ?? "").filter(a => a)
    }

    // ---------------------------------------------------------------- ui
    PanelWindow {
        id: win
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        color: Qt.rgba(0.047, 0.047, 0.051, 0.38)     // ink scrim, under the blur threshold
        WlrLayershell.namespace: "kiri-share"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        MouseArea { anchors.fill: parent; onClicked: root.finish("") }   // click outside = cancel

        Item {
            anchors.fill: parent
            focus: true
            Keys.onEscapePressed: root.finish("")
            Keys.onReturnPressed: root.share()
            Keys.onEnterPressed: root.share()
            Keys.onTabPressed: root.tab = ({ screens: "windows", windows: "workspaces", workspaces: "screens" })[root.tab]

            Glass {
                id: card
                width: 812
                height: col.implicitHeight + 48
                anchors.centerIn: parent
                radius: Theme.radiusLg
                opacity: 0; scale: 0.985
                Component.onCompleted: { opacity = 1; scale = 1 }
                Behavior on opacity { NumberAnimation { duration: Style.normal } }
                Behavior on scale { NumberAnimation { duration: Style.normal; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.kiri } }
                MouseArea { anchors.fill: parent }   // swallow clicks so they don't cancel

                Column {
                    id: col
                    x: 24; y: 24; width: parent.width - 48
                    spacing: 18

                    // header: title left, tabs right
                    Item {
                        width: parent.width; height: 28
                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 2
                            Label { text: "Share your screen"; color: Theme.washi; font.pixelSize: 15; font.weight: Font.Medium }
                            Label { text: "Choose what the app may see"; color: Theme.stone; font.pixelSize: Style.small }
                        }
                        Row {
                            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                            spacing: 2
                            Repeater {
                                model: [{ k: "screens", t: "Screens" }, { k: "windows", t: "Windows" }, { k: "workspaces", t: "Workspaces" }]
                                MouseArea {
                                    required property var modelData
                                    readonly property bool on: root.tab === modelData.k
                                    width: tl.implicitWidth + 24; height: 28
                                    hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                    onClicked: root.tab = modelData.k
                                    Rectangle { anchors.fill: parent; radius: Theme.radiusSm
                                        color: parent.on ? Theme.slate : Theme.graphite; opacity: parent.on || parent.containsMouse ? 1 : 0
                                        Behavior on opacity { NumberAnimation { duration: Style.fast } } }
                                    Label { id: tl; anchors.centerIn: parent; text: modelData.t; font.pixelSize: Style.small
                                        color: parent.on ? Theme.washi : parent.containsMouse ? Theme.silver : Theme.stone }
                                }
                            }
                        }
                    }

                    Hairline { width: parent.width }

                    // ------------------------------------------------ screens
                    Flow {
                        visible: root.tab === "screens"
                        width: parent.width
                        spacing: 16
                        Repeater {
                            model: root.outputs
                            Tile {
                                required property var modelData
                                width: root.outputs.length > 1 ? (col.width - 16) / 2 : col.width
                                previewHeight: Math.round(width * modelData.h / modelData.w)
                                selected: root.sel === "screen:" + modelData.name
                                title: modelData.name
                                subtitle: modelData.w + " × " + modelData.h
                                source: Quickshell.screens.find(s => s.name === modelData.name) ?? null
                                onPicked: root.sel = "screen:" + modelData.name
                                onConfirmed: root.finish("screen:" + modelData.name)
                            }
                        }
                    }

                    // ------------------------------------------------ windows
                    Flickable {
                        visible: root.tab === "windows"
                        width: parent.width
                        height: Math.min(wflow.implicitHeight, 470)
                        contentHeight: wflow.implicitHeight
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds
                        Flow {
                            id: wflow
                            width: parent.width
                            spacing: 16
                            Repeater {
                                model: root.windows
                                Tile {
                                    required property var modelData
                                    width: (col.width - 32) / 3
                                    previewHeight: Math.round(width * 9 / 16)
                                    selected: root.sel === "window:" + modelData.handle
                                    title: modelData.title || modelData.cls
                                    subtitle: modelData.cls
                                    icon: root.iconFor(modelData.cls)
                                    source: root.toplevelFor(modelData)
                                    onPicked: root.sel = "window:" + modelData.handle
                                    onConfirmed: root.finish("window:" + modelData.handle)
                                }
                            }
                        }
                        Label { visible: root.windows.length === 0; text: "No windows to share"; color: Theme.stone }
                    }

                    // ------------------------------------------------ workspaces
                    Flow {
                        visible: root.tab === "workspaces"
                        width: parent.width
                        spacing: 16
                        Repeater {
                            model: root.workspaces
                            WsTile {
                                required property var modelData
                                width: (col.width - 48) / 4
                                glyph: (root.wsNames[modelData.name] ?? [modelData.name])[0]
                                title: (root.wsNames[modelData.name] ?? [modelData.name, "Workspace " + modelData.name])[1]
                                apps: root.appsOn(modelData.name)
                                current: Hyprland.focusedWorkspace?.name === modelData.name
                                selected: root.sel === "workspace-id:" + modelData.id
                                onPicked: root.sel = "workspace-id:" + modelData.id
                                onConfirmed: root.finish("workspace-id:" + modelData.id)
                            }
                        }
                        Label { visible: root.workspaces.length === 0; text: "No workspaces to share"; color: Theme.stone }
                    }

                    Hairline { width: parent.width }

                    // footer: remember · cancel · share
                    Item {
                        width: parent.width; height: 32
                        Row {
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 10
                            Toggle { anchors.verticalCenter: parent.verticalCenter; checked: root.remember; onToggled: root.remember = !root.remember }
                            Label { anchors.verticalCenter: parent.verticalCenter; text: "Remember this choice"; color: Theme.stone; font.pixelSize: Style.small }
                        }
                        Row {
                            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                            spacing: 8
                            MouseArea {
                                width: 84; height: 32; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                                onClicked: root.finish("")
                                Rectangle { anchors.fill: parent; radius: Theme.radiusSm; color: Theme.graphite; opacity: parent.containsMouse ? 1 : 0 }
                                Label { anchors.centerIn: parent; text: "Cancel"; color: parent.containsMouse ? Theme.washi : Theme.silver }
                            }
                            MouseArea {
                                readonly property bool ready: root.sel !== ""
                                width: 84; height: 32; hoverEnabled: true
                                cursorShape: ready ? Qt.PointingHandCursor : Qt.ArrowCursor
                                onClicked: if (ready) root.share()
                                Rectangle { anchors.fill: parent; radius: Theme.radiusSm
                                    color: parent.ready ? (parent.containsMouse ? "#f4f2ed" : Theme.washi) : Theme.slate
                                    Behavior on color { ColorAnimation { duration: Style.fast } } }
                                Label { anchors.centerIn: parent; text: "Share"; font.weight: Font.Medium
                                    color: parent.ready ? Theme.ink : Theme.ash }
                            }
                        }
                    }
                }
            }
        }
    }

    // a workspace: its kanji, name, and the apps on it (grey until hover/selected)
    component WsTile: MouseArea {
        id: wt
        property string glyph
        property string title
        property var apps: []
        property bool current: false
        property bool selected: false
        signal picked()
        signal confirmed()
        height: 150 + 30
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: picked()
        onDoubleClicked: confirmed()
        Rectangle {
            id: wframe
            width: parent.width; height: 150
            radius: Theme.radiusMd
            color: wt.selected ? Theme.graphite : Theme.charcoal
            border.width: wt.selected ? 2 : 1
            border.color: wt.selected ? Theme.washi : wt.containsMouse ? Theme.hairlineHi : Theme.hairline
            Behavior on border.color { ColorAnimation { duration: Style.fast } }
            Text {
                anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 22 }
                text: wt.glyph
                font.family: Theme.fontJp; font.pixelSize: 44; font.weight: Font.Medium
                color: wt.selected || wt.containsMouse ? Theme.washi : Theme.silver
                Behavior on color { ColorAnimation { duration: Style.fast } }
            }
            Row {
                anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 18 }
                spacing: 6
                Repeater {
                    model: wt.apps.slice(0, 5)
                    Item {
                        required property string modelData
                        width: 18; height: 18
                        IconImage { id: wi; anchors.fill: parent; source: root.iconFor(modelData); visible: false }
                        MultiEffect { anchors.fill: wi; source: wi; saturation: wt.selected || wt.containsMouse ? 0 : -1
                            Behavior on saturation { NumberAnimation { duration: Style.normal } } }
                    }
                }
                Label { visible: wt.apps.length === 0; text: "empty"; color: Theme.ash; font.pixelSize: Style.caption }
            }
        }
        Row {
            anchors { top: wframe.bottom; topMargin: 10; left: parent.left }
            spacing: 6
            Label { text: wt.title; color: wt.selected ? Theme.washi : Theme.silver; font.pixelSize: Style.small }
            Label { visible: wt.current; text: "· current"; color: Theme.stone; font.pixelSize: Style.small }
        }
    }

    // one selectable preview: live capture (or the app icon until it has a frame), title, subtitle
    component Tile: MouseArea {
        id: tile
        property alias source: cap.captureSource
        property int previewHeight: 120
        property bool selected: false
        property string title
        property string subtitle
        property string icon: ""
        signal picked()
        signal confirmed()
        height: previewHeight + 44
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: picked()
        onDoubleClicked: confirmed()

        Rectangle {
            id: frame
            width: parent.width; height: tile.previewHeight
            radius: Theme.radiusMd
            color: Theme.ink
            border.width: tile.selected ? 2 : 1
            border.color: tile.selected ? Theme.washi : tile.containsMouse ? Theme.hairlineHi : Theme.hairline
            Behavior on border.color { ColorAnimation { duration: Style.fast } }
            ClippingRectangle {
                anchors { fill: parent; margins: tile.selected ? 4 : 3 }
                radius: Theme.radiusSm
                color: Theme.charcoal
                ScreencopyView {
                    id: cap
                    anchors.fill: parent
                    live: true
                    constraintSize: Qt.size(width, height)
                    opacity: tile.selected || tile.containsMouse ? 1 : 0.82
                    Behavior on opacity { NumberAnimation { duration: Style.normal } }
                }
                IconImage {
                    id: bigIcon
                    visible: false
                    anchors.centerIn: parent
                    implicitSize: 40
                    source: tile.icon
                }
                MultiEffect { anchors.fill: bigIcon; source: bigIcon; visible: !cap.hasContent && tile.icon !== ""
                    saturation: tile.selected || tile.containsMouse ? 0 : -1
                    Behavior on saturation { NumberAnimation { duration: Style.normal } } }
            }
        }
        Row {
            anchors { top: frame.bottom; topMargin: 10; left: parent.left; right: parent.right }
            spacing: 8
            Item {
                id: ti; visible: tile.icon !== ""; width: 16; height: 16; anchors.verticalCenter: parent.verticalCenter
                IconImage { id: smallIcon; anchors.fill: parent; source: tile.icon; visible: false }
                MultiEffect { anchors.fill: smallIcon; source: smallIcon; saturation: tile.selected || tile.containsMouse ? 0 : -1
                    Behavior on saturation { NumberAnimation { duration: Style.normal } } }
            }
            Column {
                width: parent.width - (ti.visible ? 24 : 0)
                Label { width: parent.width; text: tile.title; color: tile.selected ? Theme.washi : Theme.silver; font.pixelSize: Style.small }
                Label { width: parent.width; text: tile.subtitle; color: Theme.stone; font.pixelSize: Style.caption; visible: text !== "" && text !== tile.title }
            }
        }
    }
}
