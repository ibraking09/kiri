pragma Singleton
import QtQuick
import Quickshell

// Motion and type tokens.
Singleton {
    // durations (ms)
    readonly property int fast: 120
    readonly property int normal: 180
    readonly property int slow: 260
    readonly property int fade: 600

    // cubic-bezier as Qt BezierSpline control points
    readonly property var kiri: [0.22, 1, 0.36, 1, 1, 1]
    readonly property var kiriOut: [0.4, 0, 1, 1, 1, 1]

    // type scale
    readonly property int caption: 11
    readonly property int small: 12
    readonly property int body: 13
    readonly property int title: 15
    readonly property int search: 20
    readonly property int heading: 28

    // spacing
    readonly property int s1: 4
    readonly property int s2: 8
    readonly property int s3: 12
    readonly property int s4: 16
    readonly property int s6: 24
    readonly property int rowHeight: 32
    readonly property int sheetPad: 16
    readonly property int shadowPad: 24   // transparent margin around floating cards for the shadow
}
