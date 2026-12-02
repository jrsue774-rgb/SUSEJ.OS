import QtQuick

// SUSEJ — métricas responsive de UNA pantalla.
// Recibe el tamaño LÓGICO disponible (ya dividido por la escala DPI) y decide
// la clase de diseño y los tamaños. Nunca usa la resolución física.
//
// Breakpoints (tamaño lógico):
//   compact  ancho < 1100 o alto < 700   800×600, 1024×600, 1024×768 (VM)
//   medium   ancho < 1600 o alto < 900   1280×800, 1366×768, 1440×900
//   wide     el resto                    1920×1080 y mayores
// Cada clase tiene tamaños base propios para barra, dock y dock lateral;
// dentro de la clase solo hay un ajuste suave (`cu`) según el ancho.
QtObject {
    id: m

    property real w: 1920
    property real h: 1080

    readonly property string cls: (w < 1100 || h < 700) ? "compact"
                                : (w < 1600 || h < 900) ? "medium" : "wide"
    readonly property bool compact: cls === "compact"
    readonly property bool medium:  cls === "medium"
    readonly property bool wide:    cls === "wide"

    // --- unidad del monitor del sistema y el reloj (sin cambios)
    readonly property real u: compact ? Math.max(0.82, Math.min(1.0, w / 1100))
                            : medium  ? Math.max(0.90, Math.min(1.0, w / 1600))
                                      : Math.max(1.0, Math.min(1.25, w / 1920))
    function px(v) { return Math.round(v * u) }

    readonly property int fs:   Math.max(12, px(14))
    readonly property int fsSm: Math.max(11, px(12))
    readonly property int fsLg: Math.max(14, px(17))
    readonly property int gap:    compact ? 6 : px(10)
    readonly property int radius: compact ? 10 : px(16)
    readonly property int iconSz: Math.max(14, px(compact ? 16 : 19))

    // --- unidad de la «cromática» (barra, dock, dock lateral, menús)
    readonly property real cu: compact ? Math.max(0.72, Math.min(0.92, w / 1100))
                             : medium  ? Math.max(0.85, Math.min(1.0, w / 1600))
                                       : Math.max(1.0, Math.min(1.2, w / 1920))
    function cpx(v) { return Math.round(v * cu) }
    // valor por clase: c(compacto, mediano, grande) → escalado con `cu`
    function c(vc, vm, vw) { return cpx(compact ? vc : medium ? vm : vw) }

    readonly property int margin: compact ? 5 : medium ? 7 : cpx(10)   // separación con el borde

    // barra superior
    readonly property int barH:      Math.max(24, c(32, 38, 44))
    readonly property int barFs:     Math.max(11, c(13.5, 14, 14.5))
    readonly property int barFsSm:   Math.max(10, c(12, 12, 12))
    readonly property int barFsLg:   Math.max(12, c(13.5, 15, 16))      // hora
    readonly property int barIcon:   Math.max(13, c(16, 17, 18))
    readonly property int barRadius: c(10, 13, 14)
    readonly property int barPadX:   c(10, 12, 14)                      // relleno lateral de cada grupo
    readonly property int barSpace:  c(10, 15, 18)                      // separación entre indicadores
    readonly property int wsCell:    Math.round(barH * 0.72)            // botón de escritorio
    readonly property int logoSz:    Math.round(barH * 0.6)

    // dock inferior
    readonly property int dockIcon: Math.max(22, c(28, 38, 46))
    readonly property int dockPad:  c(5, 7, 8)
    readonly property int dockH:    dockIcon + 2 * dockPad
    readonly property int tipRoom:  c(34, 34, 40)                       // espacio para etiqueta/zoom

    // dock lateral: con etiquetas en «wide»; solo iconos en «medium» si hay altura;
    // oculto en «compact» y en pantallas medianas bajas (1366×768): sus funciones
    // (energía incluida) pasan al dock inferior.
    readonly property bool railVisible: wide || (medium && h >= 800)
    readonly property bool railLabels:  wide
    readonly property int railIcon: c(24, 28, 32)
    readonly property int railW:    railLabels ? cpx(80) : railIcon + cpx(18)

    // reloj grande: se ajusta al hueco libre (ancho y alto)
    readonly property int clockSize: Math.round(Math.max(56, Math.min(w * 0.11, h * 0.17, 210)))
}
