import QtQuick
import qs.theme
import qs.services

// Avisos emergentes: columna arriba a la derecha (máx. 3, el más nuevo arriba).
// Se ocultan solos (las críticas no); siguen en el historial del centro.
Column {
    id: pops
    required property var m
    readonly property int cardW: m.compact ? Math.min(300, m.w - 2 * m.margin) : m.c(0, 330, 370)
    width: cardW
    spacing: m.gap

    Repeater {
        model: Notifs.popups
        delegate: NotifCard {
            required property int modelData
            m: pops.m
            width: pops.cardW
            popup: true
            entry: Notifs.byUid(modelData)
            visible: entry !== null
        }
    }
}
