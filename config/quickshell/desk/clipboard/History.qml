import QtQuick
import qs.core
import qs.hints
import qs.launcher
import qs.services

FocusScope {
    id: root
    signal chosen(var item)

    property int index: 0
    property bool armed: false      // "Clear all" waits for a second press
    readonly property var rows: {
        const q = input.text.trim().toLowerCase();
        return q ? Clips.items.filter(i => (i.kind === "image" ? "image picture screenshot" : i.text.toLowerCase()).includes(q)) : Clips.items;
    }

    onRowsChanged: if (index >= rows.length) index = Math.max(0, rows.length - 1)
    onIndexChanged: { armed = false; if (index === 0) list.positionViewAtBeginning(); else list.positionViewAtIndex(index, ListView.Contain) }
    function move(step) { if (rows.length) index = (index + step + rows.length) % rows.length }
    function clearAll() {
        if (!armed) { armed = true; return }
        armed = false;
        Clips.clear();
    }
    // Only real movement selects. Rows scrolling under a resting pointer report a position too.
    property var pointer: null
    function point(i, at) {
        if (pointer && Math.abs(at.x - pointer.x) + Math.abs(at.y - pointer.y) < 3) return;
        if (pointer) index = i;
        pointer = at;
    }

    Component.onCompleted: { input.forceActiveFocus(); appear.start() }

    Rectangle { anchors.fill: parent; color: Theme.shade }
    MouseArea { anchors.fill: parent; onClicked: Desk.dismiss() }

    Sheet {
        id: sheet
        anchors.horizontalCenter: parent.horizontalCenter
        y: Math.round(parent.height * .16)
        width: Math.min(720, parent.width - 24)
        height: 66 + 1 + list.height + 16 + 1 + 42

        ParallelAnimation {
            id: appear
            NumberAnimation { target: sheet; property: "opacity"; from: 0; to: 1; duration: Theme.quick; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curve }
            NumberAnimation { target: sheet; property: "scale"; from: .98; to: 1; duration: Theme.quick; easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.curve }
        }

        TextInput {
            id: input
            x: 24
            width: parent.width - 48
            height: 66
            clip: true
            focus: true
            color: Theme.text
            selectionColor: Theme.accent
            selectByMouse: true
            verticalAlignment: TextInput.AlignVCenter
            font.family: Theme.font
            font.pixelSize: 21
            font.variableAxes: ({ wght: 500 })
            onTextChanged: { root.index = 0; list.positionViewAtBeginning() }

            Keys.onPressed: e => {
                const ctrl = e.modifiers & Qt.ControlModifier;
                if (e.key === Qt.Key_Escape) Desk.dismiss();
                else if (e.key === Qt.Key_Down || e.key === Qt.Key_Tab || ctrl && e.key === Qt.Key_N) root.move(1);
                else if (e.key === Qt.Key_Up || e.key === Qt.Key_Backtab || ctrl && e.key === Qt.Key_P) root.move(-1);
                else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) { if (!e.isAutoRepeat) root.chosen(root.rows[root.index]) }
                // Delete still edits the search when there is text after the cursor.
                else if (e.key === Qt.Key_Delete && input.cursorPosition === input.length && !input.selectedText) { if (root.rows.length) Clips.remove(root.rows[root.index].id) }
                else return;
                e.accepted = true;
            }

            Label {
                anchors.fill: parent
                visible: !input.text
                text: "Search what you copied"
                quiet: true
                font.pixelSize: 21
            }
        }
        Rectangle { y: 66; width: parent.width; height: 1; color: Theme.line }

        ListView {
            id: list
            x: 10
            y: 73
            width: parent.width - 20
            height: Math.max(46, Math.min(420, root.height * .5, contentHeight))
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: root.rows
            delegate: ClipRow {
                required property var modelData
                required property int index
                width: list.width
                item: modelData
                selected: index === root.index
                onHovered: at => root.point(index, at)
                onChosen: root.chosen(modelData)
            }
            Label {
                visible: !root.rows.length && Clips.loaded
                x: 12
                height: 46
                text: Clips.items.length ? "Nothing found" : "Things you copy show up here."
                quiet: true
            }
        }

        Rectangle { y: parent.height - 43; width: parent.width; height: 1; color: Theme.line }
        Row {
            x: 20
            y: parent.height - 32
            spacing: 8
            Keycap { quiet: true; text: "Enter" }
            Label { text: "Paste"; quiet: true; font.pixelSize: 14; height: 22; rightPadding: 10 }
            Keycap { quiet: true; text: "Delete" }
            Label { text: "Remove"; quiet: true; font.pixelSize: 14; height: 22 }
        }
        Rectangle {
            visible: Clips.items.length > 0
            anchors { right: parent.right; rightMargin: 10 }
            y: parent.height - 36
            width: clear.implicitWidth + 20
            height: 30
            radius: 8
            color: root.armed ? Theme.danger : over.containsMouse ? Theme.hover : "transparent"
            Label { id: clear; anchors.centerIn: parent; text: root.armed ? "Press again to clear all" : "Clear all"; color: root.armed ? "white" : Theme.dim; font.pixelSize: 14; weight: 600 }
            MouseArea { id: over; anchors.fill: parent; hoverEnabled: true; onClicked: root.clearAll() }
        }
    }
}
