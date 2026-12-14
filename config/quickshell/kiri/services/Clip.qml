pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// cliphist front-end. Entries: { id, text, image }
Singleton {
    id: root
    property var entries: []
    readonly property string thumbDir: Quickshell.cachePath("clip")

    function refresh() { lister.running = true }
    function copy(e) { Quickshell.execDetached(["bash", "-c", "cliphist decode " + e.id + " | wl-copy"]) }
    function remove(e) {
        Quickshell.execDetached(["bash", "-c", "printf '%s\\t%s\\n' " + e.id + " \"$1\" | cliphist delete", "_", e.raw])
        entries = entries.filter(x => x.id !== e.id)
    }
    function wipe() { Quickshell.execDetached(["cliphist", "wipe"]); entries = [] }
    // the ?v= revision changes whenever new thumbnails are written: Qt caches a
    // failed load per URL, and rows are drawn before their thumbnails exist
    property int rev: 0
    function thumb(e) { return "file://" + thumbDir + "/" + e.id + ".png?v=" + rev }

    Process {
        id: lister
        command: ["cliphist", "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                const out = []
                for (const line of text.split("\n")) {
                    const tab = line.indexOf("\t")
                    if (tab < 0) continue
                    const id = line.slice(0, tab), body = line.slice(tab + 1)
                    const img = /^\[\[ binary data .* (png|jpeg|jpg|webp|bmp) /.test(body)
                    out.push({ id: id, raw: body, text: img ? body.replace(/^\[\[ binary data /, "").replace(/ \]\]$/, "") : body, image: img })
                    if (out.length >= 200) break
                }
                root.entries = out
                thumbs.running = true
            }
        }
    }
    // decode image entries into small cached PNGs for previews; prints how many were new
    Process {
        id: thumbs
        command: ["bash", "-c", "mkdir -p \"$1\"; n=0; while read id; do [ -f \"$1/$id.png\" ] && continue; cliphist decode \"$id\" | magick - -thumbnail 320x180 \"$1/$id.png\" 2>/dev/null && n=$((n+1)); done < <(cliphist list | head -200 | grep -E '\\[\\[ binary data .* (png|jpeg|jpg|webp|bmp) ' | cut -f1); echo $n", "_", root.thumbDir]
        stdout: StdioCollector {
            onStreamFinished: if (parseInt(text) > 0) root.rev++
        }
    }
}
