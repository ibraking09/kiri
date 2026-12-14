import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Widgets
import qs
import qs.components
import qs.services

// Wallpaper picker: an endless filmstrip. The centre is the selection, shown large; the rest
// recede and dissolve at the card's edges.
// Scroll wheel or ←/→ browse · click (or Enter) applies · G toggles ink-wash/original · Esc closes.
PanelWindow {
    id: wp
    anchors { bottom: true; left: true; right: true }
    implicitHeight: card.height + 48 + Style.shadowPad
    exclusiveZone: 0
    color: "transparent"
    visible: Ui.wallpaper || card.opacity > 0.01
    WlrLayershell.namespace: "kiri-wallpaper"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: Ui.wallpaper ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    mask: Region { item: card }

    // tile sizes (16:9) and the gap between any two of them
    readonly property int selW: 576
    readonly property int selH: 324
    readonly property int tileW: 416
    readonly property int tileH: 234
    readonly property int gap: 20

    property var files: []            // copy of Walls.files, replaced only when the list really differs
    readonly property int count: files.length
    readonly property bool loops: count >= 8      // enough tiles to fill the card without a visible seam
    property int target: 0            // selection; runs past the ends when looping
    property real pos: target         // animated: which tile is at the centre
    property bool glide: true
    Behavior on pos { enabled: wp.glide; NumberAnimation { duration: Style.slow; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.kiri } }
    readonly property int current: count ? ((target % count) + count) % count : 0
    readonly property string file: files[current] ?? ""

    // grab only once the surface is mapped and fading in — activating in the same
    // tick as `visible` lets Hyprland clear the grab at once, closing the picker
    HyprlandFocusGrab { active: Ui.wallpaper && card.opacity > 0.5; windows: [wp]; onCleared: Ui.wallpaper = false }
    onVisibleChanged: if (visible) { Walls.refresh(); select(Walls.files, Walls.current.replace(/^.*\//, "")) }
    // show a list with this file at the centre, without animating there
    function select(list, name) {
        glide = false
        if (list.join("\n") !== files.join("\n")) files = list
        target = Math.max(0, files.indexOf(name))
        glide = true
    }
    Connections { target: Walls; function onFilesChanged() { if (wp.visible) wp.select(Walls.files, wp.file || Walls.current.replace(/^.*\//, "")) } }

    // "07-kiso-suhara-rain.jpg" → "Kiso Suhara Rain"; particles stay lower-case
    function title(f) {
        const small = ["no", "ni", "at", "after", "in", "of", "on", "the", "and"]
        return (f ?? "").replace(/\.[^.]+$/, "").replace(/^\d+[-_]/, "").split(/[-_ ]+/)
            .map((w, i) => i > 0 && small.includes(w) ? w : w.charAt(0).toUpperCase() + w.slice(1)).join(" ")
    }
    function inUse(f) { return f !== "" && Walls.current.endsWith((Walls.graded ? "/graded/" : "/originals/") + f) }
    // how far tile i is from a position, the short way round when looping
    function offset(i, from) { const d = i - from; return loops ? d - Math.round(d / count) * count : d }
    function step(d) { if (count) target = loops ? target + d : Math.max(0, Math.min(count - 1, target + d)) }
    function applyCurrent() { if (file) Walls.apply(file) }

    Glass {
        id: card
        anchors.horizontalCenter: parent.horizontalCenter
        y: Style.shadowPad + (Ui.wallpaper ? 0 : 12)
        width: Math.min(parent.width - 96, 2192)
        height: strip.height + footer.height
        radius: Theme.radiusLg
        tint: Theme.glassStrong
        opacity: Ui.wallpaper ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Ui.wallpaper ? Style.normal : Style.fast } }
        Behavior on y { NumberAnimation { duration: Style.normal; easing.type: Easing.BezierSpline; easing.bezierCurve: Style.kiri } }

        Item {
            anchors.fill: parent
            focus: Ui.wallpaper
            Keys.onPressed: e => {
                if (e.key === Qt.Key_Escape) Ui.wallpaper = false
                else if (e.key === Qt.Key_Left || e.key === Qt.Key_H) wp.step(-1)
                else if (e.key === Qt.Key_Right || e.key === Qt.Key_L) wp.step(1)
                else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) wp.applyCurrent()
                else if (e.key === Qt.Key_G) Walls.graded = !Walls.graded
                e.accepted = true
            }

            Item {
                id: strip
                anchors { left: parent.left; right: parent.right; top: parent.top; leftMargin: 1; rightMargin: 1 }
                height: 24 + wp.selH + 16
                // dissolve at both edges instead of ending in a cut
                layer.enabled: true
                layer.effect: MultiEffect { maskEnabled: true; maskSource: edges; maskThresholdMin: 0.5; maskSpreadAtMin: 1 }

                Repeater {
                    model: wp.files
                    MouseArea {
                        id: d
                        required property string modelData
                        required property int index
                        // signed distance from the centre, in tiles
                        readonly property real t: wp.offset(index, wp.pos)
                        readonly property real a: Math.abs(t)
                        readonly property real f: Math.max(0, 1 - a)      // 1 at the centre, 0 from the first neighbour on
                        width: wp.tileW + (wp.selW - wp.tileW) * f
                        height: wp.tileH + (wp.selH - wp.tileH) * f
                        // size and place come from the same number, so every gap stays `gap` wide mid-motion too
                        x: strip.width / 2 - width / 2 + Math.sign(t) * (Math.min(1, a) * ((wp.selW + wp.tileW) / 2 + wp.gap) + Math.max(0, a - 1) * (wp.tileW + wp.gap))
                        y: 24 + (wp.selH - height) / 2
                        visible: x < strip.width && x + width > 0
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: { wp.step(wp.offset(index, wp.target)); Walls.apply(modelData) }

                        ClippingRectangle {
                            anchors.fill: parent
                            radius: Theme.radiusMd
                            color: Theme.graphite
                            Image {
                                anchors.fill: parent
                                source: d.a < 5 ? Walls.thumb(d.modelData) : ""      // two tiles ahead of what's visible
                                sourceSize: Qt.size(960, 540)
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                retainWhileLoading: true
                                mipmap: true
                            }
                            Rectangle {   // neighbours sit in shade
                                anchors.fill: parent
                                color: Theme.ink
                                opacity: (1 - d.f) * (d.containsMouse ? 0.12 : 0.42)
                                Behavior on opacity { enabled: d.f === 0; NumberAnimation { duration: Style.fast } }
                            }
                        }
                        Rectangle {   // selection hairline
                            anchors { fill: parent; margins: -5 }
                            radius: Theme.radiusMd + 5
                            color: "transparent"
                            border.width: 1
                            border.color: Theme.washi
                            opacity: d.f * d.f * d.f * 0.85     // only as a tile settles
                        }
                        Rectangle {   // the wallpaper in use
                            visible: wp.inUse(d.modelData)
                            anchors { right: parent.right; bottom: parent.bottom; margins: 10 }
                            width: 10; height: 10; radius: 5; color: Theme.scrim
                            Rectangle { anchors.centerIn: parent; width: 6; height: 6; radius: 3; color: Theme.washi }
                        }
                    }
                }
                Label { anchors.centerIn: parent; visible: wp.count === 0; color: Theme.stone
                    text: "No wallpapers in ~/.local/share/kiri/wallpapers" }
            }
            Item {
                id: edges
                anchors.fill: strip
                visible: false
                layer.enabled: true
                Rectangle {
                    anchors.fill: parent
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0; color: "transparent" }
                        GradientStop { position: 0.06; color: "white" }
                        GradientStop { position: 0.94; color: "white" }
                        GradientStop { position: 1; color: "transparent" }
                    }
                }
            }

            // one line of text: grade · title · counter
            Item {
                id: footer
                anchors { left: parent.left; right: parent.right; top: strip.bottom; leftMargin: 24; rightMargin: 24 }
                height: 64

                Row {
                    anchors { left: parent.left; top: parent.top; topMargin: 10 }
                    spacing: 4
                    Repeater {
                        model: [{ name: "ink-wash", on: true }, { name: "original", on: false }]
                        MouseArea {
                            id: seg
                            required property var modelData
                            readonly property bool active: Walls.graded === modelData.on
                            width: sl.implicitWidth + 20; height: 24
                            hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                            onClicked: Walls.graded = modelData.on
                            Rectangle { anchors.fill: parent; radius: Theme.radiusSm; color: Theme.slate; opacity: seg.active ? 1 : 0
                                Behavior on opacity { NumberAnimation { duration: Style.fast } } }
                            Label { id: sl; anchors.centerIn: parent; font.pixelSize: Style.small; text: seg.modelData.name
                                color: seg.active ? Theme.washi : seg.containsMouse ? Theme.silver : Theme.stone }
                        }
                    }
                }

                Column {
                    anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: 4 }
                    spacing: 4
                    visible: wp.count > 0
                    Label { anchors.horizontalCenter: parent.horizontalCenter; color: Theme.washi; font.pixelSize: Style.title; font.weight: Font.Medium
                        text: wp.title(wp.file) }
                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        spacing: 6
                        readonly property bool used: wp.inUse(wp.file)
                        Rectangle { visible: parent.used; anchors.verticalCenter: parent.verticalCenter; width: 5; height: 5; radius: 2.5; color: Theme.washi }
                        Label { color: Theme.stone; font.pixelSize: Style.small; text: parent.used ? "in use" : "enter or click to apply" }
                    }
                }

                Label { anchors { right: parent.right; top: parent.top; topMargin: 14 }
                    font.pixelSize: Style.small; color: Theme.stone
                    text: wp.count ? (wp.current + 1) + " / " + wp.count : "" }
            }

            // scroll wheel: one wallpaper per notch (high-resolution wheels accumulate to 120)
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.NoButton
                property real acc: 0
                onWheel: e => {
                    acc += (e.angleDelta.y !== 0 ? e.angleDelta.y : -e.angleDelta.x)
                    while (acc >= 120) { wp.step(-1); acc -= 120 }
                    while (acc <= -120) { wp.step(1); acc += 120 }
                }
            }
        }
    }

    IpcHandler { target: "wallpaper"; function toggle(): void { Ui.toggleWallpaper() } }
}
