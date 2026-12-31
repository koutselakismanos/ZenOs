pragma Singleton
import QtQuick
import Quickshell

// Colours and sizes from the approved sketch. Light values come after the dark ones.
Singleton {
    id: root
    property bool light: false
    readonly property color shell: light ? "#eff1f4" : "#16191f"
    readonly property color pane: light ? "#fcfdfe" : "#20242b"
    readonly property color text: light ? "#1c2027" : "#eceff3"
    readonly property color dim: light ? "#5d6572" : "#9da5b2"
    readonly property color night: light ? "#ffffff" : "#16191f"
    readonly property color fill: ink(light ? .055 : .065)
    readonly property color hover: ink(light ? .095 : .12)
    readonly property color line: ink(light ? .09 : .075)
    readonly property color edge: ink(light ? .13 : .1)
    readonly property color accent: "#1f6feb"
    readonly property color accentText: light ? "#1b62cf" : "#8bb2f4"
    readonly property color sheet: light ? Qt.rgba(246 / 255, 248 / 255, 250 / 255, .9) : Qt.rgba(27 / 255, 31 / 255, 38 / 255, .86)
    readonly property color shade: Qt.rgba(8 / 255, 11 / 255, 17 / 255, .42)

    readonly property int barWidth: 40
    readonly property int gap: 12
    readonly property int slow: 300
    readonly property int quick: 150
    // cubic-bezier(.2,.9,.2,1): use with easing.type: Easing.BezierSpline
    readonly property var curve: [.2, .9, .2, 1, 1, 1]
    readonly property string font: face.name || "sans-serif"

    function ink(a) { return light ? Qt.rgba(28 / 255, 42 / 255, 70 / 255, a) : Qt.rgba(226 / 255, 235 / 255, 250 / 255, a) }

    FontLoader { id: face; source: Quickshell.shellPath("assets/fonts/Commissioner.ttf") }
}
