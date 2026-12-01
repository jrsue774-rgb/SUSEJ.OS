import QtQuick
import qs.theme

// Capa de escritorio (detrás de las ventanas): fondo + reloj + widgets.
// `reserveTop/Bottom/Left/Right` = espacio ocupado por barra, dock y paneles,
// para que el reloj se coloque solo en el área libre.
Item {
    id: d
    required property var m
    property int reserveTop: m.barH + m.margin
    property int reserveBottom: 0
    property int reserveLeft: 0
    property int reserveRight: 0

    Wallpaper { anchors.fill: parent }

    BigClock {
        m: d.m
        x: d.reserveLeft + m.gap
        width: parent.width - d.reserveLeft - d.reserveRight - 2 * m.gap
        y: d.reserveTop + m.gap
        // en compacto el reloj ocupa la parte alta del hueco; en grande, ~55 %
        height: Math.max(60, (parent.height - d.reserveTop - d.reserveBottom) * (m.compact ? 0.55 : 0.62))
    }
}
