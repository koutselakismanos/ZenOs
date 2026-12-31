import QtQuick
import Quickshell
import qs.core

// Push the pointer into a corner of a screen and wait there; do it again to go back.
Scope {
    id: root
    property var screen

    Variants {
        // Top left, top right, bottom left, bottom right: the order of Desk.corners.
        model: [0, 1, 2, 3]
        Corner {
            required property int modelData
            screen: root.screen
            at: modelData
        }
    }
}
