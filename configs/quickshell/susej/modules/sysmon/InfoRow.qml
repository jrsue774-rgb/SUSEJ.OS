import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.widgets

// Fila simple: icono + etiqueta + valor (+ barra opcional).
RowLayout {
    id: ir
    required property var m
    property string icon: ""
    property string label: ""
    property string value: ""
    property string sub: ""
    property real bar: -1               // 0..1 → barra de uso
    property color valueColor: Theme.text
    spacing: m.px(12)

    Item {
        Layout.preferredWidth: m.px(46); Layout.preferredHeight: m.px(30)
        Ico { anchors.centerIn: parent; name: ir.icon; font.pixelSize: m.px(22); color: Theme.textDim }
    }
    Column {
        Layout.fillWidth: true
        spacing: 1
        RowLayout {
            width: parent.width
            Txt { text: ir.label; font.pixelSize: m.fsSm; color: Theme.textDim }
            Item { Layout.fillWidth: true }
            Txt { text: ir.sub; font.pixelSize: m.fsSm; color: Theme.textDim }
        }
        Txt { text: ir.value; font.pixelSize: m.fs + 1; font.weight: Font.DemiBold; color: ir.valueColor }
        Rectangle {
            visible: ir.bar >= 0
            width: parent.width; height: 4; radius: 2
            color: Qt.rgba(1, 1, 1, 0.08)
            Rectangle {
                width: parent.width * Math.max(0, Math.min(1, ir.bar)); height: parent.height; radius: 2
                gradient: Gradient { orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: Theme.accent }
                    GradientStop { position: 1; color: ir.bar > 0.9 ? Theme.danger : Theme.accent2 } }
            }
        }
    }
}
