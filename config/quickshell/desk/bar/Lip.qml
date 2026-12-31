import QtQuick
import QtQuick.Shapes
import qs.core

// The lit top edge of a sheet of glass, just inside its rounded corners. Fill the sheet with it.
Shape {
    id: root
    property real radius
    readonly property real r: Math.max(0, radius - 1.5)
    preferredRendererType: Shape.CurveRenderer
    ShapePath {
        strokeColor: Theme.lip
        strokeWidth: 1
        fillColor: "transparent"
        startX: 1.5; startY: 1.5 + root.r
        PathArc { x: 1.5 + root.r; y: 1.5; radiusX: root.r; radiusY: root.r }
        PathLine { x: root.width - 1.5 - root.r; y: 1.5 }
        PathArc { x: root.width - 1.5; y: 1.5 + root.r; radiusX: root.r; radiusY: root.r }
    }
}
