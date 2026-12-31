import QtQuick
import QtQuick.Shapes
import qs.core
import qs.services

Item {
    id: root
    implicitWidth: 340
    implicitHeight: column.height + 48

    Component.onCompleted: Sys.watchers++
    Component.onDestruction: Sys.watchers--

    function gb(bytes) { return (bytes / 1073741824).toFixed(1) }

    Column {
        id: column
        x: 24; y: 24
        width: parent.width - 48

        Label { text: "How the computer is doing"; font.pixelSize: 20; weight: 600; bottomPadding: 16 }

        Shape {
            id: graph
            width: parent.width
            height: 84
            preferredRendererType: Shape.CurveRenderer
            // The newest sample is at the right edge.
            readonly property var points: {
                const h = Sys.history, step = width / 47;
                return h.map((v, i) => Qt.point(width - (h.length - 1 - i) * step, height - 2 - v * (height - 4)));
            }
            ShapePath {
                strokeWidth: -1
                fillColor: Qt.alpha(Theme.accent, .16)
                PathPolyline {
                    path: graph.points.length > 1 ? [Qt.point(graph.points[0].x, graph.height), ...graph.points, Qt.point(graph.width, graph.height)] : []
                }
            }
            ShapePath {
                strokeColor: Theme.accent
                strokeWidth: 1.75
                fillColor: "transparent"
                joinStyle: ShapePath.RoundJoin
                PathPolyline { path: graph.points.length > 1 ? graph.points : [] }
            }
        }
        Item { width: 1; height: 14 }

        Meter { name: "Processor"; value: Math.round(Sys.cpu * 100) + "%"; fill: Sys.cpu; bar: Theme.accent }
        Meter { visible: Sys.memTotal > 0; name: "Memory"; value: root.gb(Sys.memUsed) + " of " + root.gb(Sys.memTotal) + " GB"; fill: Sys.memUsed / Sys.memTotal }
        Meter { visible: Sys.diskSize > 0; name: "Disk"; value: Math.round(Sys.diskUsed / 1e9) + " of " + Math.round(Sys.diskSize / 1e9) + " GB"; fill: Sys.diskUsed / Sys.diskSize }
        Meter { visible: Sys.temperature > 0; name: "Temperature"; value: Math.round(Sys.temperature) + " °C"; fill: Sys.temperature / 100 }

        Label { text: "Busiest apps"; quiet: true; font.pixelSize: 14; weight: 500; topPadding: 4; bottomPadding: 6 }
        Repeater {
            model: 4
            Item {
                required property int index
                readonly property var row: Sys.busiest[index]
                width: column.width
                height: 24
                Label { text: parent.row?.name ?? ""; anchors.verticalCenter: parent.verticalCenter; width: parent.width - 70 }
                Label { text: parent.row ? Math.round(parent.row.cpu) + "%" : ""; quiet: true; anchors { right: parent.right; verticalCenter: parent.verticalCenter } }
            }
        }
    }
}
