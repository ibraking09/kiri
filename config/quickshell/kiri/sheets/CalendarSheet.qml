import QtQuick
import Quickshell
import qs
import qs.components
import qs.services

// 十二月 · December 2026 — Monday-first month grid; today is a washi square.
Sheet {
    id: cal
    name: "calendar"
    cardWidth: 292
    readonly property var kanjiMonths: ["一月", "二月", "三月", "四月", "五月", "六月", "七月", "八月", "九月", "十月", "十一月", "十二月"]
    property date today: new Date()
    property int offset: 0            // months from today
    readonly property date shown: new Date(today.getFullYear(), today.getMonth() + offset, 1)
    onOpenChanged: if (open) { today = new Date(); offset = 0 }

    function cells() {
        const first = new Date(shown.getFullYear(), shown.getMonth(), 1)
        const lead = (first.getDay() + 6) % 7
        const out = []
        for (let i = 0; i < 42; i++) out.push(new Date(shown.getFullYear(), shown.getMonth(), 1 - lead + i))
        return out
    }

    Item {
        width: parent.width; height: 28
        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 9
            Text { id: kanji; text: cal.kanjiMonths[cal.shown.getMonth()]
                font.family: Theme.fontJp; font.pixelSize: 17; font.weight: Font.Medium
                font.letterSpacing: 1; renderType: Text.NativeRendering
                color: Theme.washi; anchors.verticalCenter: parent.verticalCenter }
            Label { text: Qt.formatDate(cal.shown, "MMMM yyyy"); color: Theme.stone; font.pixelSize: Style.small
                anchors.baseline: kanji.baseline }
        }
        Row {
            anchors { right: parent.right; verticalCenter: parent.verticalCenter }
            IconButton { icon: "chev-l"; iconSize: 14; onClicked: cal.offset-- }
            IconButton { icon: "chev-r"; iconSize: 14; onClicked: cal.offset++ }
        }
    }

    Grid {
        id: grid
        columns: 7
        width: parent.width
        readonly property real cell: width / 7
        Repeater {
            model: ["M", "T", "W", "T", "F", "S", "S"]
            Label { required property string modelData; required property int index
                width: grid.cell; height: 24; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
                text: modelData; font.pixelSize: Style.caption; color: index >= 5 ? Theme.ash : Theme.stone }
        }
        Repeater {
            model: cal.cells()
            Item {
                required property var modelData
                readonly property bool inMonth: modelData.getMonth() === cal.shown.getMonth()
                readonly property bool isToday: modelData.toDateString() === cal.today.toDateString()
                width: grid.cell; height: 32
                Rectangle { anchors.centerIn: parent; width: 28; height: 28; radius: Theme.radiusSm
                    color: Theme.washi; visible: parent.isToday }
                Label { anchors.centerIn: parent; text: modelData.getDate(); font.pixelSize: Style.small
                    font.weight: parent.isToday ? Font.DemiBold : Font.Normal
                    color: parent.isToday ? Theme.ink : parent.inMonth ? Theme.silver : Theme.ash }
            }
        }
    }

    Item {
        width: parent.width; height: 20
        visible: cal.offset !== 0
        TextButton { anchors.right: parent.right; text: "Today"; onClicked: cal.offset = 0 }
    }
}
