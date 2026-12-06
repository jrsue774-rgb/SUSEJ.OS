pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// SUSEJ — ajustes del usuario guardados en ~/.config/susej/settings.json
//   dynamicColors  true = colores del fondo (Matugen) · false = tema fijo SUSEJ
//   clockLang      "es" (por defecto), "en", "ja", "zh" — idioma del día y la fecha
//   clockStyle     "fino" (por defecto), "negrita" o "geometrico"
//   sysmonShown    monitor fijo del escritorio visible (medianas y grandes; por defecto no): Super+Shift+M,
//                  botón de la barra o X del panel
//   accent         "" = según dynamicColors/tema · "rojo"… = color de acento fijo elegido (Matugen genera la paleta)
//   clockAccent    reloj «Geométrico» en el color de acento (por defecto, el del texto)
Singleton {
    id: root
    readonly property string file: (Quickshell.env("HOME") || "") + "/.config/susej/settings.json"

    property bool dynamicColors: true
    property string theme: "susej"         // theme/Themes.qml
    property string clockLang: "es"
    property var place: ({ name: "Cochabamba", lat: -17.3895, lon: -66.1568 })   // ciudad del clima
    property var clockPos: ({ x: 0.5, y: 0.5 })   // centro del reloj, en fracción de la pantalla
    property bool clockAccent: false
    property string clockStyle: "fino"
    property int autoLock: 0               // minutos sin uso para bloquear; 0 = nunca
    property string accent: ""            // color de acento fijo (Controles rápidos › Apariencia)
    property bool sysmonShown: false     // por defecto oculto
    property bool welcomed: false          // la app de bienvenida ya se mostró
    property bool loaded: false

    readonly property var langs: [
        { id: "es", label: "Español", locale: "es_ES" },
        { id: "en", label: "English", locale: "en_US" },
        { id: "ja", label: "Japonés", locale: "ja_JP" },
        { id: "zh", label: "Chino",   locale: "zh_CN" }
    ]
    // colores de acento a elegir (semilla de Matugen); el filtro de fondos usa los mismos tonos
    readonly property var accents: [
        { id: "rojo",     label: "Rojo",     hex: "#ff3b5c" },
        { id: "azul",     label: "Azul",     hex: "#2f7bff" },
        { id: "verde",    label: "Verde",    hex: "#2ecc71" },
        { id: "amarillo", label: "Amarillo", hex: "#ffd23f" },
        { id: "violeta",  label: "Violeta",  hex: "#a35bff" },
        { id: "naranja",  label: "Naranja",  hex: "#ff8a1f" },
        { id: "rosa",     label: "Rosa",     hex: "#ff6fb0" }
    ]
    readonly property string accentHex: {
        for (var i = 0; i < accents.length; i++) if (accents[i].id === accent) return accents[i].hex;
        return "";
    }
    readonly property var styles: [
        { id: "fino", label: "Fino" },
        { id: "negrita", label: "Negrita" },
        { id: "geometrico", label: "Geométrico" }
    ]
    readonly property string clockLocale: {
        for (var i = 0; i < langs.length; i++) if (langs[i].id === clockLang) return langs[i].locale;
        return "es_ES";
    }

    function save() {
        if (!root.loaded || !Config.canWrite) return;   // no pisar el archivo antes de leerlo
        var t = JSON.stringify({ dynamicColors: root.dynamicColors, theme: root.theme, clockAccent: root.clockAccent, clockPos: root.clockPos, autoLock: root.autoLock, welcomed: root.welcomed, place: root.place, clockLang: root.clockLang, clockStyle: root.clockStyle, sysmonShown: root.sysmonShown, accent: root.accent }, null, 2);
        Quickshell.execDetached(["sh", "-c", 'mkdir -p "$(dirname "$1")" && printf "%s\\n" "$2" > "$1"', "sh", root.file, t]);
    }
    function setDynamic(v) { root.dynamicColors = v; root.accent = ""; root.save(); }
    // modo de color de Apariencia: "auto" (fondo), "susej" (tema fijo) o un id de Settings.accents
    function setAccentMode(mode) {
        if (mode === "auto") { root.dynamicColors = true; root.accent = ""; }
        else if (mode === "susej") { root.dynamicColors = false; root.theme = "susej"; root.accent = ""; }
        else { root.accent = mode; root.dynamicColors = false; }
        root.save();
    }
    function setPlace(p) { root.place = { name: p.name, lat: p.lat, lon: p.lon }; root.save(); }
    function setWelcomed() { if (!root.welcomed) { root.welcomed = true; root.save(); } }
    function setAutoLock(v) { root.autoLock = v; root.save(); }
    function setClockPos(x, y) { root.clockPos = { x: Math.round(x * 1e4) / 1e4, y: Math.round(y * 1e4) / 1e4 }; root.save(); }
    function setClockAccent(v) { root.clockAccent = v; root.save(); }
    function setTheme(v) { root.theme = v; root.dynamicColors = false; root.accent = ""; root.save(); }
    function setClockLang(v) { root.clockLang = v; root.save(); }
    function toggleSysmon() { root.sysmonShown = !root.sysmonShown; root.save(); }
    function setClockStyle(v) { root.clockStyle = v; root.save(); }

    FileView {
        path: root.file
        printErrors: false
        onLoaded: {
            try {
                var o = JSON.parse(text());
                if (typeof o.dynamicColors === "boolean") root.dynamicColors = o.dynamicColors;
                if (typeof o.theme === "string") root.theme = Themes.byId(o.theme).id;
                if (o.place && typeof o.place.name === "string" && typeof o.place.lat === "number" && typeof o.place.lon === "number") root.place = o.place;
                root.welcomed = o.welcomed === true;
                if ([0, 5, 10, 30].indexOf(o.autoLock) >= 0) root.autoLock = o.autoLock;
                root.clockAccent = o.clockAccent === true;
                root.sysmonShown = o.sysmonShown === true;
                if (root.accents.some(function (x) { return x.id === o.accent; })) { root.accent = o.accent; root.dynamicColors = false; }
                var cp = o.clockPos;
                if (cp && cp.x >= 0 && cp.x <= 1 && cp.y >= 0 && cp.y <= 1) root.clockPos = { x: cp.x, y: cp.y };
                if (["es", "en", "ja", "zh"].indexOf(o.clockLang) >= 0) root.clockLang = o.clockLang;
                if (root.styles.some(function (x) { return x.id === o.clockStyle; })) root.clockStyle = o.clockStyle;
            } catch (e) {}
            root.loaded = true;
        }
        onLoadFailed: root.loaded = true     // sin archivo: valores por defecto
    }
}
