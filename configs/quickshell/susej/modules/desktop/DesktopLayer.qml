import QtQuick
import qs.theme
import qs.modules.sysmon
import qs.services

// Capa de escritorio (detrás de las ventanas): fondo + reloj + widgets.
// `reserveTop/Bottom/Left/Right` = espacio ocupado por barra, dock y paneles,
// para que el reloj se coloque solo en el área libre.
Item {
    id: d
    required property var m
    property int reserveTop: m.barH + m.margin
    property int reserveBottom: 0
    property int reserveLeft: 0
    // monitor fijo a la derecha en pantallas medianas/grandes
    readonly property bool sideWidgets: !m.compact
    property int reserveRight: sideWidgets && sysmon.item ? sysmon.item.width + 2 * m.margin : 0

    Wallpaper { anchors.fill: parent }

    // clic en el escritorio: izquierdo cierra paneles abiertos, derecho abre el selector de fondos
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: function (ev) {
            if (ev.button === Qt.RightButton) ShellState.toggle("wallpaper");
            else ShellState.close();
        }
    }

    // Loader: el panel solo existe (y consulta datos) cuando se muestra
    Loader {
        id: sysmon
        active: d.sideWidgets
        anchors { right: parent.right; rightMargin: m.margin; top: parent.top; topMargin: d.reserveTop + m.gap }
        sourceComponent: SysMonPanel {
            m: d.m
            width: implicitWidth
            maxHeight: d.height - d.reserveTop - d.reserveBottom - 2 * m.gap
        }
    }

    BigClock {
        m: d.m
        x: d.reserveLeft + m.gap
        width: parent.width - d.reserveLeft - d.reserveRight - 2 * m.gap
        y: d.reserveTop + m.gap
        // en compacto el reloj ocupa la parte alta del hueco; en grande, ~55 %
        height: Math.max(60, (parent.height - d.reserveTop - d.reserveBottom) * (m.compact ? 0.55 : 0.62))
    }
}
