pragma Singleton

import QtQuick
import Quickshell

// SUSEJ — paleta, tipografía e iconos. Fuente única de verdad del estilo.
Singleton {
    id: root

    // --- colores
    // Tema fijo SUSEJ: azul profundo, negro, azul eléctrico; acentos rojo/violeta.
    // Colores dinámicos: paleta de Matugen del fondo actual (theme/Matugen.qml), si el
    // ajuste está activo y hay paleta. El cambio entre paletas es una transición suave.
    readonly property var fixedAccent: Settings.accent !== "" ? Matugen.accentColors : null   // color elegido en Apariencia
    readonly property bool dynamic: fixedAccent !== null || (Settings.dynamicColors && Matugen.colors !== null)
    // color de la paleta dinámica o, si no hay, el del tema elegido (theme/Themes.qml)
    function pick(name) {
        var t = Themes.byId(Settings.theme).colors;
        var q = Settings.accent !== "" ? Matugen.accentColors : (Settings.dynamicColors ? Matugen.colors : null);
        return q && q[name] ? q[name] : t[name];
    }
    // mismo color con otra transparencia (acepta color o texto; nunca devuelve undefined)
    function a(c, alpha) {
        var q = (typeof c === "string") ? Qt.color(c) : c;
        if (!q || q.r === undefined) return Qt.rgba(0, 0, 0, alpha);
        return Qt.rgba(q.r, q.g, q.b, alpha);
    }

    property color bg:       pick("bg")
    property color glassBase: pick("glass")
    property color glassHiBase: pick("glassHi")
    property color strokeBase: pick("stroke")
    property color accent:   pick("accent")      // azul eléctrico
    property color accent2:  pick("accent2")     // violeta
    property color text:     pick("text")
    property color textDim:  pick("textDim")
    property color textMute: pick("textMute")
    readonly property color danger: "#ff2d55"                    // rojo (avisos): siempre fijo

    readonly property int colorAnim: 700
    Behavior on bg { ColorAnimation { duration: root.colorAnim } }
    Behavior on glassBase { ColorAnimation { duration: root.colorAnim } }
    Behavior on glassHiBase { ColorAnimation { duration: root.colorAnim } }
    Behavior on strokeBase { ColorAnimation { duration: root.colorAnim } }
    Behavior on accent { ColorAnimation { duration: root.colorAnim } }
    Behavior on accent2 { ColorAnimation { duration: root.colorAnim } }
    Behavior on text { ColorAnimation { duration: root.colorAnim } }
    Behavior on textDim { ColorAnimation { duration: root.colorAnim } }
    Behavior on textMute { ColorAnimation { duration: root.colorAnim } }

    // derivados (transparencias)
    readonly property color glass:     a(glassBase, 0.62)    // fondo de paneles
    readonly property color glassHi:   a(glassHiBase, 0.55)  // hover / seleccionado
    readonly property color panel:     a(glassBase, 0.97)    // paneles flotantes casi opacos
    readonly property color stroke:    a(strokeBase, 0.28)   // borde de cristal
    readonly property color strokeHi:  a(strokeBase, 0.75)
    readonly property color accentSoft: a(accent, 0.22)      // halo / resplandor del acento
    readonly property color accentFaint: a(accent, 0.12)
    readonly property color dangerSoft: a(danger, 0.25)
    readonly property color dangerTile: "#3a0d1f"

    // --- tipografía
    readonly property string font:     "Inter"
    readonly property string fontThin: "Inter Thin"
    readonly property string iconFont: "Symbols Nerd Font"

    // --- iconos (Nerd Font)
    readonly property var icon: ({
        cpu: "\u{f4bc}",
        ram: "\u{f035b}",
        temp: "\u{f2c9}",
        gpu: "\u{f08ae}",
        disk: "\u{f02ca}",
        wifi: "\u{f05a9}",
        wifiOff: "\u{f05aa}",
        eth: "\u{f0200}",
        netOff: "\u{f0319}",
        bat: "\u{f0079}",
        batChg: "\u{f0084}",
        batNone: "\u{f0091}",
        bell: "\u{f009a}",
        bellDot: "\u{f116b}",
        play: "\u{f04b}",
        pause: "\u{f04c}",
        prev: "\u{f048}",
        next: "\u{f051}",
        music: "\u{f075a}",
        plus: "\u{f067}",
        chart: "\u{f0128}",
        chevDown: "\u{f078}",
        apps: "\u{f003b}",
        home: "\u{f02dc}",
        folder: "\u{f024b}",
        terminal: "\u{f018d}",
        web: "\u{f059f}",
        game: "\u{f0297}",
        cog: "\u{f0493}",
        power: "\u{f0425}",
        trash: "\u{f0a79}",
        lock: "\u{f033e}",
        logout: "\u{f0343}",
        reboot: "\u{f0709}",
        code: "\u{f0169}",
        pulse: "\u{f0430}",
        chevRight: "\u{f054}",
        chevLeft: "\u{f053}",
        close: "\u{f0156}",
        up: "\u{f005d}",
        down: "\u{f0045}",
        list: "\u{f0279}",
        image: "\u{f02e9}",
        window: "\u{f05b6}",
        check: "\u{f012c}",
        bellOff: "\u{f009b}",
        moon: "\u{f0594}",
        broom: "\u{f00e2}",
        info: "\u{f02fc}",
        alert: "\u{f0026}",
        search: "\u{f0349}",
        palette: "\u{f03d8}",
        camera: "\u{f0100}",
        record: "\u{f044a}",
        clipboard: "\u{f0192}",
        grid: "\u{f0570}",
        package: "\u{f03d6}",
        download: "\u{f01da}",
        delete: "\u{f01b4}",
        stop: "\u{f04db}",
        video: "\u{f0567}",
        crop: "\u{f019e}",
        monitor: "\u{f0379}",
        sunny: "\u{f0599}",
        partly: "\u{f0595}",
        cloudy: "\u{f0590}",
        fog: "\u{f0591}",
        rainy: "\u{f0597}",
        pouring: "\u{f0596}",
        storm: "\u{f0593}",
        snow: "\u{f0598}",
        pin: "\u{f034e}",
        humidity: "\u{f058e}",
        wind: "\u{f059d}",
        volHigh: "\u{f057e}",
        volLow: "\u{f057f}",
        volMid: "\u{f0580}",
        volOff: "\u{f0581}",
        bright: "\u{f00df}",
        wifi1: "\u{f091f}",
        wifi2: "\u{f0922}",
        wifi3: "\u{f0925}",
        wifi4: "\u{f0928}",
        bt: "\u{f00af}",
        btOff: "\u{f00b2}",
        refresh: "\u{f0450}",
        tune: "\u{f062e}"
    })

    // --- animación (en VM sin GPU se desactivan las periódicas: cada fotograma cuesta CPU)
    readonly property bool anim: (Quickshell.env("SUSEJ_VM") || "") !== "1"
    readonly property int animFast: 140
    readonly property int animMed: 240
}
