pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Wallpaper library: graded images + thumbnails produced by tools/grade-wallpapers.
Singleton {
    id: root
    readonly property string base: Quickshell.env("HOME") + "/.local/share/kiri/wallpapers"
    property bool graded: true
    property var files: []           // basenames
    property string current: ""      // absolute path

    function dir() { return base + (graded ? "/graded" : "/originals") }
    function thumb(f) { return "file://" + base + "/thumbs/" + (graded ? "" : "orig-") + f.replace(/\.[^.]+$/, ".jpg") }
    function path(f) { return dir() + "/" + f }
    function apply(f) {
        Quickshell.execDetached([Quickshell.env("HOME") + "/.config/kiri/bin/kiri-wallpaper", "set", path(f)])
        current = path(f)
    }
    function refresh() { lister.running = true; cur.running = true }

    Process {
        id: lister
        command: ["bash", "-c", "ls -1 \"$1\" 2>/dev/null | grep -iE '\\.(png|jpe?g|webp)$' | sort", "_", root.dir()]
        stdout: StdioCollector { onStreamFinished: root.files = text.split("\n").filter(s => s.length) }
    }
    Process {
        id: cur
        command: [Quickshell.env("HOME") + "/.config/kiri/bin/kiri-wallpaper", "current"]
        stdout: StdioCollector { onStreamFinished: root.current = text.trim() }
    }
    onGradedChanged: refresh()
    Component.onCompleted: refresh()
}
