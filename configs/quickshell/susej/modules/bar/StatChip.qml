import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.widgets

// Indicador de la barra: icono + (etiqueta encima del valor en «wide»).
RowLayout {
    id: chip
    required property var m
    property string icon: ""
    property string label: ""
    property string value: ""
    property color valueColor: Theme.text
    spacing: Math.max(4, m.cpx(7))

    // en «medium» los chips con etiqueta la muestran en línea en vez del icono
    readonly property bool inlineLabel: m.medium && chip.label !== "" && chip.label !== "Temp"
    Ico { visible: !chip.inlineLabel; name: chip.icon; font.pixelSize: m.barIcon; color: Theme.textDim }
    Txt { visible: chip.inlineLabel; text: chip.label; font.pixelSize: m.barFsSm; font.weight: Font.DemiBold; color: Theme.textDim }
    Column {
        spacing: -2
        Txt { visible: m.wide; text: chip.label; font.pixelSize: m.barFsSm; color: Theme.textDim }
        Txt { text: chip.value; font.pixelSize: m.wide ? m.barFs : m.barFsSm + 1; font.weight: Font.DemiBold; color: chip.valueColor }
    }
}
