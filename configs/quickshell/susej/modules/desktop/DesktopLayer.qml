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
    // monitor fijo a la derecha en pantallas medianas/grandes; Super+Shift+M lo oculta o muestra (se recuerda)
    readonly property bool sideWidgets: !m.compact && Settings.sysmonShown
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
        active: d.sideWidgets && !ShellState.sysmonOpen      // abierto como flotante, no se repite aquí
        anchors { right: parent.right; rightMargin: m.margin; top: parent.top; topMargin: d.reserveTop + m.gap }
        sourceComponent: SysMonPanel {
            m: d.m
            hideable: true
            onHideRequested: Settings.toggleSysmon()
            width: implicitWidth
            maxHeight: d.height - d.reserveTop - d.reserveBottom - 2 * m.gap
        }
    }

    // espacio que ocupa el panel abierto (arriba a la derecha o sobre el dock): el reloj se aparta
    readonly property int panelW: ["quick", "notifs", "calendar", "sysmon"].indexOf(ShellState.panel) >= 0
        ? Math.min(width * 0.6, (m.compact ? 330 : m.c(0, 360, 390)) + 2 * m.margin) : 0
    readonly property int panelH: ShellState.powerOpen && !m.railVisible ? Power.actions.length * Math.max(28, m.c(28, 32, 36)) + 40 : 0

    BigClock {
        m: d.m
        anchors.fill: parent
        freeL: d.reserveLeft + m.gap
        freeR: Math.max(d.reserveRight, d.panelW) + m.gap
        freeT: d.reserveTop + m.gap
        freeB: d.reserveBottom + d.panelH + m.gap
        maxH: Math.max(60, (d.height - d.reserveTop - d.reserveBottom) * (m.compact ? 0.55 : 0.62))
    }
}
