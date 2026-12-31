import QtQuick
import QtQuick.Shapes

// A line icon on a 24-unit grid. "path" is SVG path data.
Item {
    id: root
    property string path
    property color color: Theme.text
    property real size: 18
    property real stroke: 1.75
    implicitWidth: size
    implicitHeight: size
    Shape {
        width: 24; height: 24
        scale: root.size / 24
        transformOrigin: Item.TopLeft
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: root.color
            strokeWidth: root.stroke
            fillColor: "transparent"
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin
            PathSvg { path: root.path }
        }
    }
}
