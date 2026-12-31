import QtQuick
import qs.core

Column {
    id: root
    property var audio
    readonly property real level: Math.max(0, Math.min(1, audio?.volume ?? 0))
    function set(v) {
        if (!audio) return;
        audio.volume = Math.max(0, Math.min(1, v));
        audio.muted = false;
    }

    topPadding: 8
    spacing: 4

    Label { text: "Sound"; quiet: true; font.pixelSize: 14; weight: 500 }
    Row {
        spacing: 8
        Tap {
            width: 30; height: 30
            onClicked: if (root.audio) root.audio.muted = !root.audio.muted
            Glyph { anchors.centerIn: parent; path: root.audio?.muted ? Icons.mute : Icons.sound; color: root.audio?.muted ? Theme.dim : Theme.text }
        }
        Item {
            id: slider
            width: root.width - 38
            height: 30
            activeFocusOnTab: true
            Keys.onLeftPressed: root.set(root.level - .05)
            Keys.onRightPressed: root.set(root.level + .05)

            Rectangle {
                y: 12; width: parent.width; height: 6; radius: 3
                color: Theme.hover
                Rectangle { width: knob.x + 10; height: 6; radius: 3; color: root.audio?.muted ? Theme.dim : Theme.accent }
            }
            Rectangle {
                id: knob
                x: root.level * (slider.width - width)
                y: 5; width: 20; height: 20; radius: 10
                color: "white"
                border { width: slider.activeFocus ? 2 : 0; color: Theme.accentText }
            }
            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                preventStealing: true
                function at(mx) { root.set((mx - 10) / (width - 20)) }
                onPressed: mouse => at(mouse.x)
                onPositionChanged: mouse => at(mouse.x)
                onWheel: wheel => root.set(root.level + (wheel.angleDelta.y > 0 ? .05 : -.05))
            }
        }
    }
}
