import QtQuick

// SUSEJ — métricas responsive de UNA pantalla.
// Recibe el tamaño LÓGICO disponible (ya dividido por la escala DPI) y decide
// la clase de diseño y los tamaños. Nunca usa la resolución física.
QtObject {
    id: m

    property real w: 1920
    property real h: 1080

    // clase de diseño: "compact" (VirtualBox / pantallas pequeñas), "medium", "wide"
    readonly property string cls: (w < 1100 || h < 700) ? "compact"
                                : (w < 1600 || h < 900) ? "medium" : "wide"
    readonly property bool compact: cls === "compact"
    readonly property bool medium:  cls === "medium"
    readonly property bool wide:    cls === "wide"

    // unidad base: escala suave dentro de cada clase, con límites
    readonly property real u: compact ? Math.max(0.82, Math.min(1.0, w / 1100))
                            : medium  ? Math.max(0.90, Math.min(1.0, w / 1600))
                                      : Math.max(1.0, Math.min(1.25, w / 1920))

    function px(v) { return Math.round(v * u) }

    // tipografía (mínimos de legibilidad)
    readonly property int fs:   Math.max(11, px(13))
    readonly property int fsSm: Math.max(10, px(11))
    readonly property int fsLg: Math.max(13, px(16))

    // barra
    readonly property int barH:   compact ? Math.max(34, px(38)) : px(52)
    readonly property int margin: compact ? 6 : px(12)    // separación con el borde
    readonly property int gap:    compact ? 6 : px(10)
    readonly property int radius: compact ? 10 : px(16)
    readonly property int iconSz: Math.max(14, px(compact ? 16 : 19))

    // dock inferior
    readonly property int dockIcon: compact ? 34 : medium ? px(44) : px(52)
    readonly property int dockPad:  compact ? 6 : px(10)
    readonly property int dockH:    dockIcon + 2 * dockPad
    readonly property int tipRoom:  compact ? 30 : px(40)      // espacio para etiqueta/zoom
    // dock lateral: con etiquetas en «wide», solo iconos en «medium», oculto en «compact»
    readonly property bool railVisible: !compact
    readonly property bool railLabels:  wide
    readonly property int railIcon: wide ? px(40) : px(30)
    readonly property int railW:    railLabels ? px(92) : railIcon + px(22)

    // reloj grande: se ajusta al hueco libre (ancho y alto)
    readonly property int clockSize: Math.round(Math.max(56, Math.min(w * 0.11, h * 0.17, 210)))
}
