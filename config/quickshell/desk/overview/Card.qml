import QtQuick
import Quickshell
import qs.core

Item {
    id: cell
    property var board
    property int ws
    property bool dragging: false
    readonly property bool selected: board.selected === ws
    z: dragging ? 1 : 0

    Rectangle {
        anchors.fill: parent
        radius: 15
        color: Qt.rgba(1, 1, 1, cell.board.dropTarget === cell.ws || cell.selected ? .14 : area.containsMouse ? .12 : .075)
    }
    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; onClicked: cell.board.open(cell.ws) }

    Repeater {
        model: ScriptModel { values: Desk.windowsOn(cell.ws) }
        Preview {
            required property var modelData
            card: cell
            toplevel: modelData
        }
    }

    Rectangle {
        anchors { fill: parent; margins: -1 }
        visible: cell.selected || cell.board.dropTarget === cell.ws
        radius: 16
        color: "transparent"
        border { width: 2.5; color: "white" }
    }

    Item {
        y: cell.height + 8
        width: cell.width
        height: cell.board.titleHeight - 8

        Row {
            anchors.centerIn: parent
            spacing: 12
            Label {
                id: number
                text: cell.ws
                color: Qt.rgba(1, 1, 1, .62)
                font.pixelSize: 17
                weight: 500
                height: 26
            }
            Item {
                width: Math.min(cell.width - 50, Math.max(input.text ? input.contentWidth : placeholder.implicitWidth, 24) + 4)
                height: 26
                Label {
                    id: placeholder
                    visible: !input.text && !input.activeFocus
                    text: "Give it a title"
                    color: Qt.rgba(1, 1, 1, .62)
                    font.pixelSize: 17
                    weight: 500
                    height: parent.height
                }
                TextInput {
                    id: input
                    property bool cancelled: false
                    anchors.fill: parent
                    clip: true
                    color: "white"
                    selectionColor: Theme.accent
                    selectByMouse: true
                    maximumLength: 60
                    font.family: Theme.font
                    font.pixelSize: 17
                    font.variableAxes: ({ wght: 500 })
                    verticalAlignment: TextInput.AlignVCenter

                    function save() { Desk.setTitle(cell.ws, text) }
                    function leave() { cell.board.forceActiveFocus() }
                    onActiveFocusChanged: {
                        if (activeFocus) { cancelled = false; cell.board.selected = cell.ws }
                        else { if (!cancelled) save(); cursorPosition = 0 }
                    }
                    Keys.onReturnPressed: leave()
                    Keys.onEnterPressed: leave()
                    Keys.onEscapePressed: { cancelled = true; text = Desk.title(cell.ws); leave() }
                    // Closing the view counts as leaving.
                    Component.onDestruction: if (activeFocus && !cancelled) save()

                    Binding on text {
                        when: !input.activeFocus
                        value: Desk.title(cell.ws)
                        restoreMode: Binding.RestoreNone
                    }
                }
                MouseArea {
                    anchors.fill: parent
                    enabled: !input.activeFocus
                    cursorShape: Qt.IBeamCursor
                    onClicked: { input.forceActiveFocus(); input.selectAll() }
                }
            }
        }
    }
}
