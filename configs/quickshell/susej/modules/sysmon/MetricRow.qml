import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.widgets

// Fila del monitor: anillo + valor + subtítulo + gráfica.
RowLayout {
    id: row
    required property var m
    property string label: ""
    property real value: 0              // 0..1; < 0 = no disponible
    property string sub: ""
    property var hist: []
    property color color: Theme.accent
    spacing: m.px(12)

    Ring {
        Layout.preferredWidth: m.px(46); Layout.preferredHeight: m.px(46)
        value: row.value; color: row.color; label: row.label
    }
    Column {
        Layout.preferredWidth: m.px(78)
        spacing: 0
        Txt { text: row.label; font.pixelSize: m.fs; color: Theme.text }
        Txt {
            text: row.value < 0 ? "N/D" : Math.round(row.value * 100) + "%"
            font.pixelSize: m.fsLg; font.weight: Font.DemiBold
            color: row.value < 0 ? Theme.textMute : Theme.text
        }
        Txt { text: row.sub; font.pixelSize: m.fsSm; color: Theme.textDim; width: parent.width }
    }
    Item {
        Layout.fillWidth: true
        Layout.preferredHeight: m.px(40)
        Sparkline { anchors.fill: parent; values: row.hist; color: row.color; visible: row.value >= 0 }
        Txt {
            anchors.centerIn: parent
            visible: row.value < 0
            text: "No disponible"
            font.pixelSize: m.fsSm; color: Theme.textMute
        }
    }
}
