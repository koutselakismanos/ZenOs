import QtQuick

Text {
    property bool quiet: false
    color: quiet ? Theme.dim : Theme.text
    font.family: Theme.font
    font.pixelSize: 15
    // The font file is variable, so weight is set on its axis.
    property int weight: 420
    font.variableAxes: ({ wght: weight })
    elide: Text.ElideRight
    textFormat: Text.PlainText
    verticalAlignment: Text.AlignVCenter
}
