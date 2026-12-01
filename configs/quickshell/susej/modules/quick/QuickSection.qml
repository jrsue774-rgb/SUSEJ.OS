import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.widgets

// Tarjeta de una sección de los controles rápidos: icono, título, estado y,
// a la derecha, un control opcional (`trailing`). Debajo, el contenido (`default`).
// Si `available` es false muestra «No disponible» y el motivo (`reason`).
Rectangle {
    id: qs_
    required property var m
    property string icon: ""
    property color iconColor: Theme.accent
    property string title: ""
    property string status: ""
    property bool available: true
    property string reason: ""
    property alias trailing: trail.data
    default property alias content: body.data

    implicitHeight: col.implicitHeight + 2 * pad
    readonly property int pad: m.c(9, 10, 12)
    radius: m.barRadius
    color: Qt.rgba(1, 1, 1, 0.04)
    border.width: 1
    border.color: Theme.stroke

    ColumnLayout {
        id: col
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: qs_.pad }
        spacing: m.c(6, 8, 8)
        RowLayout {
            Layout.fillWidth: true
            spacing: 10
            Rectangle {
                Layout.preferredWidth: m.c(28, 30, 32); Layout.preferredHeight: Layout.preferredWidth
                radius: width * 0.3
                color: qs_.available ? Qt.rgba(0.18, 0.48, 1, 0.16) : Qt.rgba(1, 1, 1, 0.05)
                Ico { anchors.centerIn: parent; name: qs_.icon; font.pixelSize: m.barIcon + 1; color: qs_.available ? qs_.iconColor : Theme.textMute }
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0
                Txt { Layout.fillWidth: true; text: qs_.title; font.pixelSize: m.barFs + 1; font.weight: Font.DemiBold }
                Txt {
                    Layout.fillWidth: true
                    text: qs_.available ? qs_.status : "No disponible"
                    font.pixelSize: m.barFsSm
                    color: qs_.available ? Theme.textDim : Theme.textMute
                }
            }
            Item {
                id: trail
                visible: qs_.available
                Layout.preferredWidth: childrenRect.width; Layout.preferredHeight: childrenRect.height
            }
        }
        Txt {   // motivo de «No disponible»
            visible: !qs_.available && qs_.reason !== ""
            Layout.fillWidth: true
            text: qs_.reason
            font.pixelSize: m.barFsSm
            color: Theme.textMute
            wrapMode: Text.Wrap
        }
        ColumnLayout {
            id: body
            visible: qs_.available
            Layout.fillWidth: true
            spacing: 6
        }
    }
}
