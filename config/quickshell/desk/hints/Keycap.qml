import QtQuick
import qs.core

// A key, light on dark. "quiet" is the faint kind used inside sheets.
Rectangle {
    property alias text: label.text
    property bool quiet: false
    implicitHeight: quiet ? 22 : 24
    implicitWidth: Math.max(quiet ? 30 : 24, label.implicitWidth + 16)
    radius: quiet ? 6 : 7
    color: quiet ? Theme.fill : Theme.text

    Label {
        id: label
        anchors.centerIn: parent
        color: parent.quiet ? Theme.dim : Theme.night
        font.pixelSize: 13
        weight: parent.quiet ? 500 : 600
    }
}
