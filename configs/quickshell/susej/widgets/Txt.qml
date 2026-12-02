import QtQuick
import qs.theme

// Texto SUSEJ: Inter, peso medio (500) y cifras de ancho fijo (tnum), para que la hora
// y los porcentajes no «bailen» al cambiar. Títulos y números importantes: DemiBold.
Text {
    color: Theme.text
    font.family: Theme.font
    font.weight: Font.Medium
    font.features: ({ "tnum": 1 })
    verticalAlignment: Text.AlignVCenter
    elide: Text.ElideRight
}
