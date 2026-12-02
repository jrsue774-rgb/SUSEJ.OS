import QtQuick
import qs.theme

// Botón de opción SUSEJ (píldora): seleccionado = color de acento.
Rectangle {
    id: chip
    required property var m
    property string label: ""
    property bool selected: false
    signal clicked()

    width: t.implicitWidth + 22
    height: Math.max(26, m.barFs + 14)
    radius: height / 2
    color: selected ? Theme.accent : (ma.containsMouse ? Theme.glassHi : "transparent")
    border.width: 1
    border.color: selected ? Theme.accent : Theme.stroke
    Behavior on color { ColorAnimation { duration: Theme.animFast } }
    Txt {
        id: t
        anchors.centerIn: parent
        text: chip.label
        font.pixelSize: chip.m.barFsSm + 1
        font.weight: chip.selected ? Font.DemiBold : Font.Normal
        color: chip.selected ? "white" : Theme.textDim
    }
    MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: chip.clicked() }
}
