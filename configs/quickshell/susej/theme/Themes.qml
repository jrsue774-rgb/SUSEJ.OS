pragma Singleton

import QtQuick
import Quickshell

// Temas originales de SUSEJ: colores + fondo propio (CC0). Elegir uno desactiva los
// colores dinámicos de Matugen; al reactivarlos, el tema queda guardado para volver.
Singleton {
    readonly property var list: [
        { id: "susej", name: "SUSEJ", desc: "Azul eléctrico y rojo", wall: "susej-noche.png", colors: {
            bg: "#05081a", glass: "#080d29", glassHi: "#1a296b", stroke: "#5c8fff", accent: "#2f7bff", accent2: "#8a3dff",
            text: "#eef2ff", textDim: "#a9b3d9", textMute: "#6d77a3" } },
        { id: "aurora", name: "Aurora", desc: "Turquesa sobre azul polar", wall: "susej-aurora.png", colors: {
            bg: "#03121a", glass: "#062029", glassHi: "#0f4a57", stroke: "#4fd6d0", accent: "#0e9aa0", accent2: "#3f7be0",
            text: "#ecfbfa", textDim: "#a5cfd0", textMute: "#6c9699" } },
        { id: "cumbre", name: "Cumbre", desc: "Violeta de montaña", wall: "susej-cumbre.png", colors: {
            bg: "#0d071c", glass: "#170d30", glassHi: "#3c2575", stroke: "#b08cff", accent: "#8552f2", accent2: "#d1478f",
            text: "#f5f0ff", textDim: "#c2b4e2", textMute: "#8a7bb0" } },
        { id: "brasa", name: "Brasa", desc: "Ámbar sobre carbón", wall: "susej-medianoche.png", colors: {
            bg: "#100a07", glass: "#1b120d", glassHi: "#50301a", stroke: "#f0a35e", accent: "#c8641b", accent2: "#b8414a",
            text: "#fdf4ec", textDim: "#d6bda9", textMute: "#9c8372" } }
    ]
    function byId(id) { for (var i = 0; i < list.length; i++) if (list[i].id === id) return list[i]; return list[0]; }
}
