import QtQuick
import qs.theme

// Selector de posición del reloj: una pantalla en miniatura con 9 celdas. Si el reloj se
// arrastró a otro sitio, ninguna celda queda marcada y un punto hueco indica dónde está.
Rectangle {
    id: pp
    property var pos: ({ x: 0.5, y: 0.5 })
    signal chosen(real px, real py)
    readonly property var rows: ["Arriba", "Centro", "Abajo"]
    readonly property var cols: ["izquierda", "centro", "derecha"]
    function nameOf(p) {
        var c = p.x * 2, r = p.y * 2;
        if (c % 1 !== 0 || r % 1 !== 0) return "Personalizada";
        return r === 1 && c === 1 ? "Centro" : rows[r] + (c === 1 ? "" : " " + cols[c]);
    }
    implicitWidth: 138; implicitHeight: 84
    radius: 10
    color: Qt.rgba(0, 0, 0, 0.22)
    border.width: 1; border.color: Theme.stroke

    Grid {
        anchors { fill: parent; margins: 5 }
        columns: 3; spacing: 4
        Repeater {
            model: 9
            Rectangle {
                id: cell
                required property int index
                readonly property real px: (index % 3) / 2
                readonly property real py: Math.floor(index / 3) / 2
                readonly property bool sel: pp.pos.x === px && pp.pos.y === py
                width: (pp.width - 18) / 3; height: (pp.height - 18) / 3
                radius: 6
                color: sel ? Theme.accent : ma.containsMouse ? Theme.glassHi : Qt.rgba(1, 1, 1, 0.05)
                border.width: activeFocus ? 2 : 0; border.color: Theme.strokeHi
                activeFocusOnTab: true
                Keys.onReturnPressed: pp.chosen(px, py)
                Keys.onSpacePressed: pp.chosen(px, py)
                Behavior on color { ColorAnimation { duration: 150 } }
                Rectangle { anchors.centerIn: parent; width: 14; height: 5; radius: 2.5; color: cell.sel ? "white" : Theme.textMute }
                MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: pp.chosen(cell.px, cell.py) }
            }
        }
    }
    Rectangle {
        visible: pp.nameOf(pp.pos) === "Personalizada"
        width: 18; height: 9; radius: 4.5
        color: "transparent"; border.width: 2; border.color: Theme.accent
        x: Math.max(3, Math.min(pp.width - width - 3, pp.pos.x * pp.width - width / 2))
        y: Math.max(3, Math.min(pp.height - height - 3, pp.pos.y * pp.height - height / 2))
    }
}
