import QtQuick
import Quickshell
import qs.core
import qs.services

// Up to three new notifications, on the same surface as the panels.
Item {
    implicitWidth: 370
    implicitHeight: column.height + 24

    Column {
        id: column
        x: 12; y: 12
        width: 346
        Repeater {
            model: ScriptModel { values: Notifs.banners }
            Column {
                id: banner
                required property var modelData
                required property int index
                width: column.width

                Rectangle { visible: banner.index > 0; width: parent.width; height: 1; color: Theme.line }
                NoteCard {
                    id: card
                    width: parent.width
                    note: banner.modelData
                    idle: "transparent"
                    over: Theme.fill
                    banner: true
                }
                Timer {
                    interval: 5000
                    // Restarts in full after the pointer leaves.
                    running: !card.hovered && card.urgent === false
                    onTriggered: Notifs.expire(banner.modelData)
                }
            }
        }
    }
}
