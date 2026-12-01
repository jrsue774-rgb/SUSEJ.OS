pragma Singleton

import QtQuick
import Quickshell

// SUSEJ — paleta, tipografía e iconos. Fuente única de verdad del estilo.
Singleton {
    id: root

    // --- colores (tema fijo SUSEJ: azul profundo, negro, azul eléctrico; acentos rojo/violeta)
    readonly property color bg:        "#05081a"
    readonly property color glass:     Qt.rgba(0.03, 0.05, 0.16, 0.62)   // fondo de paneles
    readonly property color glassHi:   Qt.rgba(0.10, 0.16, 0.42, 0.55)   // hover / seleccionado
    readonly property color stroke:    Qt.rgba(0.36, 0.52, 1.0, 0.28)    // borde de cristal
    readonly property color strokeHi:  Qt.rgba(0.36, 0.60, 1.0, 0.75)
    readonly property color accent:    "#2f7bff"     // azul eléctrico
    readonly property color accent2:   "#8a3dff"     // violeta
    readonly property color danger:    "#ff2d55"     // rojo
    readonly property color text:      "#eef2ff"
    readonly property color textDim:   "#a9b3d9"
    readonly property color textMute:  "#6d77a3"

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
