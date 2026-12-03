pragma Singleton

import QtQuick
import Quickshell
import qs.theme

// SUSEJ — color dominante de cada fondo, para el filtro del carrusel.
// Analiza las imágenes de una en una (reducidas a 64 px) y solo con el carrusel abierto;
// el resultado queda en memoria.
Singleton {
    id: root
    property var groups: ({})      // ruta → "rojo" | "naranja" | "verde" | "azul" | "violeta" | "neutro"
    property string _cur: ""
    readonly property var defs: [
        { id: "rojo",    label: "Rojos",            color: "#ff3b5c" },
        { id: "naranja", label: "Naranjas",         color: "#ff9f2e" },
        { id: "verde",   label: "Verdes",           color: "#2ecc71" },
        { id: "azul",    label: "Azules",           color: "#2f7bff" },
        { id: "violeta", label: "Violetas",         color: "#a35bff" },
        { id: "neutro",  label: "Oscuros y grises", color: "#8c93a8" }
    ]

    // media circular de tonos, ponderada por saturación × brillo
    function classify(colors) {
        var x = 0, y = 0, w = 0;
        for (var i = 0; i < colors.length; i++) {
            var c = colors[i], k = c.hsvSaturation * c.hsvValue;
            if (c.hsvHue < 0) continue;
            x += Math.cos(c.hsvHue * 2 * Math.PI) * k; y += Math.sin(c.hsvHue * 2 * Math.PI) * k; w += k;
        }
        if (colors.length === 0 || w / colors.length < 0.10) return "neutro";
        var h = (Math.atan2(y, x) * 180 / Math.PI + 360) % 360;
        return h < 15 || h >= 330 ? "rojo" : h < 70 ? "naranja" : h < 170 ? "verde" : h < 252 ? "azul" : "violeta";
    }
    function step() {
        if (root._cur !== "" || !ShellState.wallpaperOpen) return;
        var l = Wallpapers.list;
        for (var i = 0; i < l.length; i++) if (!root.groups[l[i]]) { root._cur = l[i]; giveUp.restart(); return; }
    }
    function done(g) {
        giveUp.stop();
        var o = Object.assign({}, root.groups); o[root._cur] = g; root.groups = o;
        root._cur = ""; Qt.callLater(root.step);
    }
    ColorQuantizer {
        source: root._cur !== "" ? Wallpapers.url(root._cur) : ""
        depth: 3
        rescaleSize: 64
        onColorsChanged: if (root._cur !== "" && colors.length > 0) root.done(root.classify(colors))
    }
    Timer { id: giveUp; interval: 4000; onTriggered: root.done("neutro") }   // imagen ilegible
    Connections { target: Wallpapers; function onListChanged() { root.step(); } }
    Connections { target: ShellState; function onPanelChanged() { root.step(); } }
}
