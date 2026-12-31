import QtQuick
import qs.core

// An app's icon from the theme, or a plain tile when the theme has none.
Item {
    id: root
    property string source
    property real size: 32
    implicitWidth: size
    implicitHeight: size

    Image {
        anchors.fill: parent
        visible: root.source
        source: root.source
        sourceSize: Qt.size(root.size * 2, root.size * 2)
        asynchronous: true
    }
    Rectangle {
        anchors.fill: parent
        visible: !root.source
        radius: root.size * .27
        color: Theme.fill
        Glyph { anchors.centerIn: parent; path: Icons.app; size: root.size * .58 }
    }
}
