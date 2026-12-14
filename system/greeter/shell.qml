// 霧 KIRI — login greeter for greetd, built on Quickshell.
// Same composition as the lock screen: clock, date, hairline and password
// field in the left third, おかえり written vertically on the right, and a
// quiet corner with session / restart / power. Single user, detected from
// /etc/passwd (first uid 1000–59999 with a login shell) or KIRI_GREETER_USER.
//
// Runs under cage via /etc/greetd/kiri-greeter/run.sh, which falls back to
// ReGreet if this fails to start. KIRI_GREETER_DEMO=1 previews it without
// greetd: any password except "demo" fails, "demo" plays the launch fade.
// KIRI_GREETER_PREVIEW=failed|picker (demo only) freezes a state for screenshots.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Greetd
import qs

ShellRoot {
    id: root
    readonly property bool demo: Quickshell.env("KIRI_GREETER_DEMO") === "1"
    readonly property string stateDir: Quickshell.env("KIRI_GREETER_STATE") || "/var/lib/kiri-greeter"
    readonly property string background: Quickshell.env("KIRI_GREETER_BG") || "/usr/share/backgrounds/kiri/greeter.jpg"

    property string user: Quickshell.env("KIRI_GREETER_USER") || ""
    property var sessions: []          // [{ file, name, exec, desktopNames }]
    property int sessionIndex: 0
    property string lastSession: ""
    property bool busy: false
    property bool failed: false
    property bool leaving: false
    property string info: ""            // non-prompt PAM messages

    // ── data ─────────────────────────────────────────────────────
    Process {
        running: root.user === ""
        command: ["sh", "-c", "awk -F: '$3>=1000 && $3<60000 && $7 !~ /(nologin|false)$/ { print $1; exit }' /etc/passwd"]
        stdout: StdioCollector { onStreamFinished: root.user = text.trim() }
    }
    Process {
        running: true
        command: ["sh", Qt.resolvedUrl("sessions.sh").toString().replace("file://", "")]
        stdout: StdioCollector {
            onStreamFinished: {
                root.sessions = text.split("\n").filter(l => l.length).map(l => {
                    const [file, name, exec, dn] = l.split("\t")
                    return { file: file, name: name || file, exec: exec, desktopNames: dn || "" }
                })
                root.pickSession()
            }
        }
    }
    FileView {
        id: lastFile
        path: root.stateDir + "/last-session"
        printErrors: false
        onLoaded: { root.lastSession = text().trim(); root.pickSession() }
    }
    function pickSession() {
        let i = sessions.findIndex(s => s.file === lastSession)
        if (i < 0) i = sessions.findIndex(s => s.file === "hyprland.desktop")
        sessionIndex = Math.max(0, i)
    }

    // ── auth flow ────────────────────────────────────────────────
    function submit() {
        if (busy || leaving || field.text.length === 0) return
        failed = false; info = ""; busy = true
        if (demo) { demoTimer.start(); return }
        if (!user) { fail(); return }
        Greetd.createSession(user)
    }
    function fail() {
        busy = false; failed = true
        field.text = ""
        failTimer.restart()
        if (!demo && Greetd.state !== GreetdState.Inactive) Greetd.cancelSession()
    }
    function launch() {
        const s = sessions[sessionIndex]
        if (!s) { fail(); return }
        lastFile.setText(s.file + "\n")
        const cmd = s.exec.replace(/%[a-zA-Z]/g, "").trim().split(/\s+/)
        const desk = s.desktopNames.split(";").filter(x => x)[0] || s.name.split(" ")[0]
        const env = ["XDG_SESSION_TYPE=wayland", "XDG_SESSION_DESKTOP=" + desk,
                     "XDG_CURRENT_DESKTOP=" + (s.desktopNames.replace(/;$/, "").replace(/;/g, ":") || desk)]
        launchTimer.cmd = cmd; launchTimer.env = env
        leaving = true
        launchTimer.start()
    }
    Timer {   // let the fade-out play, then hand over to greetd
        id: launchTimer
        property var cmd: []
        property var env: []
        interval: 320
        onTriggered: root.demo ? Qt.quit() : Greetd.launch(cmd, env, true)
    }
    Timer { id: demoTimer; interval: 600; onTriggered: field.text === "demo" ? root.launch() : root.fail() }
    Timer { id: failTimer; interval: 1800; onTriggered: root.failed = false }

    Connections {
        target: Greetd
        function onAuthMessage(message, error, responseRequired, echoResponse) {
            if (responseRequired) Greetd.respond(field.text)
            else root.info = message
        }
        function onAuthFailure(message) { root.fail() }
        function onReadyToLaunch() { root.launch() }
        function onError(error) { root.info = error; root.fail() }
    }

    SystemClock { id: clock; precision: SystemClock.Minutes }

    Component.onCompleted: {
        if (!demo) return
        const p = Quickshell.env("KIRI_GREETER_PREVIEW") || ""
        if (p === "failed") { failed = true; failTimer.interval = 3600000; failTimer.restart() }
        if (p === "picker") Qt.callLater(() => picker.visible = true)
    }

    // ── surface ──────────────────────────────────────────────────
    FloatingWindow {
        id: win
        color: Theme.ink
        title: "KIRI greeter"

        Item {
            id: stage
            anchors.fill: parent
            opacity: root.leaving ? 0 : 1
            Behavior on opacity { NumberAnimation { duration: 300; easing.type: Easing.BezierSpline; easing.bezierCurve: [0.4, 0, 1, 1, 1, 1] } }

            Image {
                anchors.fill: parent
                source: "file://" + root.background
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                opacity: status === Image.Ready ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 600 } }
            }
            // click on empty space: close the picker, give focus back to the field
            MouseArea { anchors.fill: parent; onClicked: { picker.visible = false; field.forceActiveFocus() } }

            // left column, mirrored from hyprlock.conf
            Item {
                id: column
                x: Math.round(win.width * 0.117)
                y: Math.round(win.height / 2 - height / 2 - win.height * 0.04)
                width: 420
                height: col.implicitHeight

                Column {
                    id: col
                    spacing: 0
                    Text {
                        text: Qt.formatDateTime(clock.date, "HH:mm")
                        font.family: Theme.fontDisplay
                        font.weight: Font.ExtraLight
                        font.pixelSize: Math.round(win.height * 0.122)
                        color: Qt.alpha(Theme.washi, 0.94)
                        x: -Math.round(font.pixelSize * 0.04)   // optical: pull the first digit's side bearing in
                    }
                    Item { width: 1; height: 6 }
                    Text {
                        text: Qt.formatDateTime(clock.date, "dddd · d MMMM")
                        font.family: Theme.fontUi
                        font.pixelSize: 20
                        color: Qt.alpha(Theme.silver, 0.85)
                    }
                    Item { width: 1; height: 26 }
                    Rectangle { width: 64; height: 1; color: Qt.alpha(Theme.washi, 0.22) }
                    Item { width: 1; height: 26 }

                    // password field — a quiet hairline
                    Rectangle {
                        id: box
                        width: 280; height: 40; radius: Theme.radiusMd
                        color: Qt.alpha(Theme.ink, 0.22)
                        border.width: 1
                        border.color: root.failed ? Qt.alpha(Theme.shu, 0.85)
                                    : root.busy ? Qt.alpha(Theme.silver, 0.55)
                                    : field.activeFocus && field.text.length ? Qt.alpha(Theme.washi, 0.26)
                                    : Qt.alpha(Theme.washi, 0.14)
                        Behavior on border.color { ColorAnimation { duration: 300 } }

                        TextInput {
                            id: field
                            anchors.fill: parent
                            anchors.leftMargin: 14; anchors.rightMargin: 14
                            verticalAlignment: TextInput.AlignVCenter
                            horizontalAlignment: TextInput.AlignHCenter
                            echoMode: TextInput.Password
                            passwordCharacter: "•"
                            passwordMaskDelay: 0
                            font.family: Theme.fontUi
                            font.pixelSize: 15
                            font.letterSpacing: 3
                            color: Qt.alpha(Theme.washi, 0.92)
                            selectionColor: Theme.slate
                            cursorVisible: false
                            cursorDelegate: Item {}
                            focus: true
                            enabled: !root.busy && !root.leaving
                            onTextChanged: if (text.length) root.failed = false
                            onAccepted: root.submit()
                            Keys.onEscapePressed: text = ""
                        }
                        Text {
                            anchors.centerIn: parent
                            visible: field.text.length === 0
                            text: root.failed ? "try again" : root.busy ? "" : "·  ·  ·"
                            font.family: Theme.fontUi
                            font.pixelSize: 14
                            color: root.failed ? Theme.stone : Qt.alpha(Theme.silver, 0.8)
                        }
                    }
                    Item { width: 1; height: 12 }
                    Text {   // PAM info messages (rare), e.g. "account expires soon"
                        visible: root.info.length > 0
                        width: 280
                        wrapMode: Text.Wrap
                        text: root.info
                        font.family: Theme.fontUi
                        font.pixelSize: 13
                        color: Theme.stone
                    }
                }
            }

            // right third: おかえり, tategaki, and the hanko
            Column {
                x: Math.round(win.width - win.width * 0.242) - width / 2
                anchors.verticalCenter: parent.verticalCenter
                anchors.verticalCenterOffset: -Math.round(win.height * 0.06)
                spacing: 14
                Repeater {
                    model: ["お", "か", "え", "り"]
                    Text {
                        required property string modelData
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: modelData
                        font.family: Theme.fontJp
                        font.pixelSize: 27
                        color: Qt.alpha(Theme.washi, 0.78)
                    }
                }
                Item { width: 1; height: 22 }
                Rectangle {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 6; height: 6; radius: 1
                    color: Qt.alpha(Theme.shu, 0.85)
                }
            }

            // bottom-right corner: session · restart · power
            Row {
                id: corner
                anchors { right: parent.right; bottom: parent.bottom; rightMargin: 36; bottomMargin: 30 }
                spacing: 6

                Text {   // hover hint for the icon buttons
                    anchors.verticalCenter: parent.verticalCenter
                    text: restartBtn.containsMouse ? "Restart" : powerBtn.containsMouse ? "Shut down" : ""
                    font.family: Theme.fontUi
                    font.pixelSize: 13
                    color: Theme.silver
                    rightPadding: 6
                }
                CornerButton {
                    id: sessionBtn
                    width: sessionLabel.implicitWidth + 40
                    active: picker.visible
                    onClicked: picker.visible = !picker.visible
                    Row {
                        anchors.centerIn: parent
                        spacing: 8
                        GIcon { name: "sliders"; size: 14; anchors.verticalCenter: parent.verticalCenter
                                color: sessionBtn.containsMouse || picker.visible ? Theme.washi : Qt.alpha(Theme.silver, 0.85) }
                        Text {
                            id: sessionLabel
                            anchors.verticalCenter: parent.verticalCenter
                            text: root.sessions[root.sessionIndex]?.name ?? "—"
                            font.family: Theme.fontUi
                            font.pixelSize: 13
                            color: sessionBtn.containsMouse || picker.visible ? Theme.washi : Qt.alpha(Theme.silver, 0.85)
                        }
                    }
                }
                CornerButton {
                    id: restartBtn
                    onClicked: Quickshell.execDetached(["systemctl", "reboot"])
                    GIcon { anchors.centerIn: parent; name: "restart"; size: 16
                            color: restartBtn.containsMouse ? Theme.washi : Qt.alpha(Theme.silver, 0.85) }
                }
                CornerButton {
                    id: powerBtn
                    onClicked: Quickshell.execDetached(["systemctl", "poweroff"])
                    GIcon { anchors.centerIn: parent; name: "power"; size: 16
                            color: powerBtn.containsMouse ? Theme.washi : Qt.alpha(Theme.silver, 0.85) }
                }
            }

            // session picker — a small glass list above the corner
            Rectangle {
                id: picker
                visible: false
                anchors { right: corner.right; bottom: corner.top; bottomMargin: 8 }
                width: Math.max(220, list.implicitWidth + 16)
                height: list.implicitHeight + 16
                radius: Theme.radiusLg
                color: Qt.alpha(Theme.charcoal, 0.86)
                border.width: 1
                border.color: Qt.alpha(Theme.washi, 0.08)
                Column {
                    id: list
                    anchors { left: parent.left; right: parent.right; top: parent.top; margins: 8 }
                    Text {
                        text: "SESSION"
                        font.family: Theme.fontUi; font.pixelSize: 11; font.letterSpacing: 0.7
                        color: Theme.stone
                        leftPadding: 8; topPadding: 4; bottomPadding: 6
                    }
                    Repeater {
                        model: root.sessions
                        MouseArea {
                            id: rowArea
                            required property var modelData
                            required property int index
                            width: list.width; height: 32
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: { root.sessionIndex = index; picker.visible = false; field.forceActiveFocus() }
                            Rectangle { anchors.fill: parent; radius: Theme.radiusSm; color: rowArea.containsMouse ? Theme.graphite : "transparent" }
                            Text {
                                anchors { left: parent.left; leftMargin: 8; verticalCenter: parent.verticalCenter }
                                text: rowArea.modelData.name
                                font.family: Theme.fontUi; font.pixelSize: 13
                                color: rowArea.index === root.sessionIndex ? Theme.washi : Theme.silver
                            }
                            GIcon {
                                visible: rowArea.index === root.sessionIndex
                                anchors { right: parent.right; rightMargin: 8; verticalCenter: parent.verticalCenter }
                                name: "check"; size: 14; color: Theme.washi
                            }
                        }
                    }
                }
            }
        }
    }

    component CornerButton: MouseArea {
        property bool active: false
        width: 32; height: 32
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        Rectangle {
            anchors.fill: parent
            radius: Theme.radiusSm
            color: parent.containsMouse || parent.active ? Qt.alpha(Theme.graphite, 0.85) : "transparent"
            Behavior on color { ColorAnimation { duration: 120 } }
        }
    }
}
