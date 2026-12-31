import QtQuick
import qs.core
import qs.hints

FocusScope {
    id: palette
    property var window
    property int index: 0
    // The title of the row waiting for a second Enter.
    property string armed: ""
    readonly property var rows: sources.rows(input.text)

    onRowsChanged: if (index >= rows.length) index = Math.max(0, rows.length - 1)
    onIndexChanged: { armed = ""; if (index === 0) list.positionViewAtBeginning(); else list.positionViewAtIndex(index, ListView.Contain) }

    function type(text) { input.text = text; input.forceActiveFocus() }
    function move(step) { if (rows.length) index = (index + step + rows.length) % rows.length }
    function run(i) {
        const row = rows[i];
        if (!row) return;
        index = i;
        if (row.confirm && armed !== row.title) armed = row.title;
        else if (row.stay) row.run(palette);
        // A screenshot must not catch the launcher.
        else window.leave(row.run, row.later ? 250 : 50);
    }

    Component.onCompleted: { input.forceActiveFocus(); appear.start() }

    Sources { id: sources }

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
            onTextChanged: { palette.index = 0; palette.armed = ""; list.positionViewAtBeginning() }

            Keys.onPressed: e => {
                const ctrl = e.modifiers & Qt.ControlModifier;
                if (e.key === Qt.Key_Escape) Desk.dismiss();
                else if (e.key === Qt.Key_Down || e.key === Qt.Key_Tab || ctrl && e.key === Qt.Key_N) palette.move(1);
                else if (e.key === Qt.Key_Up || e.key === Qt.Key_Backtab || ctrl && e.key === Qt.Key_P) palette.move(-1);
                else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) { if (!e.isAutoRepeat) palette.run(palette.index) }
                else return;
                e.accepted = true;
            }

            Label {
                anchors.fill: parent
                visible: !input.text
                text: "Search workspaces, windows, apps and commands"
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
            height: Math.max(46, Math.min(400, palette.height * .48, contentHeight))
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: palette.rows
            delegate: ResultRow {
                required property var modelData
                required property int index
                width: list.width
                row: modelData
                heading: index === 0 || palette.rows[index - 1]?.group !== modelData.group
                selected: index === palette.index
                armed: selected && palette.armed === modelData.title
                onHovered: palette.index = index
                onChosen: palette.run(index)
            }
            Label {
                visible: !palette.rows.length
                x: 12
                height: 46
                text: "Nothing found"
                quiet: true
            }
        }

        Rectangle { y: parent.height - 43; width: parent.width; height: 1; color: Theme.line }
        Row {
            x: 20
            y: parent.height - 32
            spacing: 8
            Keycap { quiet: true; text: "Enter" }
            Label { text: "Open"; quiet: true; font.pixelSize: 14; height: 22 }
        }
        Row {
            anchors { right: parent.right; rightMargin: 20 }
            y: parent.height - 32
            spacing: 8
            Keycap { quiet: true; text: "Esc" }
            Label { text: "Close"; quiet: true; font.pixelSize: 14; height: 22 }
        }
    }
}
