import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.widgets

// Menú de energía (bloquear, cerrar sesión, reiniciar, apagar).
Glass {
    id: pm
    required property var m
    signal done()
    radius: m.barRadius
    implicitWidth: col.implicitWidth + 2 * m.cpx(8)
    implicitHeight: col.implicitHeight + 2 * m.cpx(8)

    ColumnLayout {
        id: col
        anchors.centerIn: parent
        spacing: 2
        Repeater {
            model: Power.actions
            delegate: Rectangle {
                required property var modelData
                Layout.preferredWidth: Math.max(m.c(140, 150, 160), row.implicitWidth + 24)
                Layout.preferredHeight: Math.max(28, m.c(28, 32, 36))
                radius: m.cpx(9)
                color: ma.containsMouse ? (modelData.id === "poweroff" ? Qt.rgba(1, 0.18, 0.33, 0.25) : Theme.glassHi) : "transparent"
                RowLayout {
                    id: row
                    anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter }
                    spacing: 10
                    Ico { name: modelData.glyph; font.pixelSize: m.barIcon; color: modelData.id === "poweroff" ? Theme.danger : Theme.textDim }
                    Txt { text: modelData.label; font.pixelSize: m.barFs }
                }
                Clickable { id: ma; anchors.fill: parent; onClicked: { Power.run(modelData.id); pm.done(); } }
            }
        }
    }
}
