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
    // teclado: ↑ ↓ eligen y Enter ejecuta; al abrir no hay nada elegido (Enter no apaga por error)
    property int cur: -1
    onVisibleChanged: cur = -1
    function key(k) {
        var n = Power.actions.length;
        if (k === Qt.Key_Escape) pm.done();
        else if (k === Qt.Key_Down || k === Qt.Key_Tab) cur = (cur + 1) % n;
        else if (k === Qt.Key_Up || k === Qt.Key_Backtab) cur = cur <= 0 ? n - 1 : cur - 1;
        else if ((k === Qt.Key_Return || k === Qt.Key_Enter) && cur >= 0) { var id = Power.actions[cur].id; pm.done(); Power.run(id); }
        else return false;
        return true;
    }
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
                required property int index
                Layout.preferredWidth: Math.max(m.c(140, 150, 160), row.implicitWidth + 24)
                Layout.preferredHeight: Math.max(28, m.c(28, 32, 36))
                radius: m.cpx(9)
                color: ma.containsMouse || pm.cur === index ? (modelData.id === "poweroff" ? Theme.dangerSoft : Theme.glassHi) : "transparent"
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
