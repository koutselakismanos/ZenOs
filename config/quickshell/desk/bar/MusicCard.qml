import QtQuick
import qs.core

Rectangle {
    id: root
    property var player
    // Art from disk only: the shell never fetches anything from the network.
    readonly property string art: /^(file|data|image):/.test(player?.trackArtUrl ?? "") ? player.trackArtUrl : ""

    height: Math.max(96, words.height + 24)
    radius: 16
    color: Theme.fill

    Image {
        id: cover
        x: 12; y: 12
        width: 72; height: 72
        visible: status === Image.Ready
        source: root.art
        sourceSize: Qt.size(144, 144)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }

    Column {
        id: words
        x: cover.visible ? 97 : 14
        y: 12
        width: root.width - x - 10
        spacing: 2
        Label { width: parent.width; text: root.player?.trackTitle ?? ""; weight: 600 }
        Label { width: parent.width; text: root.player?.trackArtist ?? ""; visible: text !== ""; quiet: true; font.pixelSize: 14; wrapMode: Text.Wrap; maximumLineCount: 2 }
        Row {
            x: -8
            Tap {
                width: 34; height: 30
                visible: root.player?.canTogglePlaying ?? false
                onClicked: root.player.togglePlaying()
                Glyph { anchors.centerIn: parent; path: root.player?.isPlaying ? Icons.pause : Icons.play }
            }
            Tap {
                width: 34; height: 30
                visible: root.player?.canGoNext ?? false
                onClicked: root.player.next()
                Glyph { anchors.centerIn: parent; path: Icons.next }
            }
        }
    }
}
