import QtQuick
import QtQuick.Shapes
import qs

// Vector line icon from Icons.paths (copied from the shell at install time).
Item {
    id: root
    property string name
    property color color: Theme.silver
    property real size: 16
    property real stroke: 1.5
    readonly property var def: Icons.paths[name] ?? ({})

    implicitWidth: size
    implicitHeight: size

    Behavior on color { ColorAnimation { duration: 120 } }

    Shape {
        width: 16; height: 16
        scale: root.size / 16
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: root.def.s ? root.color : "transparent"
            strokeWidth: root.stroke
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: root.def.s ?? "" }
        }
        ShapePath {
            strokeColor: "transparent"
            strokeWidth: 0
            fillColor: root.def.f ? root.color : "transparent"
            PathSvg { path: root.def.f ?? "" }
        }
    }
}
