pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// SUSEJ — paleta dinámica a partir del fondo con Matugen.
// Matugen solo se ejecuta cuando cambia el fondo (update), nunca en bucle; el resultado
// se guarda en ~/.cache/susej/palette.json y se reutiliza si el fondo es el mismo.
// Sin Matugen o si falla: `colors` = null y el tema usa los colores fijos de SUSEJ.
Singleton {
    id: root
    readonly property string cacheFile: (Quickshell.env("HOME") || "") + "/.cache/susej/palette.json"

    // paleta del color de acento fijo (Settings.accent): `matugen color`, mismas reglas de legibilidad
    property var accentColors: null
    readonly property string accentHex: Settings.accentHex
    onAccentHexChanged: accentProc.start()
    property var colors: null          // { source, accent, accent2, bg, glass, glassHi, stroke, text, textDim, textMute }
    property string image: ""          // imagen de la que sale `colors`
    property bool available: true      // matugen instalado
    property bool busy: false
    property string error: ""
    property string _pending: ""
    property bool _cacheRead: false

    function update(path) {
        if (!path) return;
        if (!root._cacheRead) { root._pending = path; return; }   // esperar a la caché
        if (path === root.image && root.colors) return;           // ya calculada
        root._pending = "";
        root.busy = true;
        root.error = "";
        proc.command = ["matugen", "image", path, "-m", "dark", "--json", "hex", "--dry-run", "--quiet", "--prefer", "saturation"];
        proc.img = path;
        proc.running = true;
    }

    // tono de una paleta tonal de Matugen (0..100)
    function tone(pals, name, t) {
        var p = pals[name] || {};
        var v = p["" + t];
        return v ? (v.color || v) : "#808080";
    }
    function lum(hex) {
        var c = Qt.color(hex), a = [c.r, c.g, c.b].map(function (x) { return x <= 0.03928 ? x / 12.92 : Math.pow((x + 0.055) / 1.055, 2.4); });
        return 0.2126 * a[0] + 0.7152 * a[1] + 0.0722 * a[2];
    }
    function contrast(a, b) { var la = lum(a), lb = lum(b); return (Math.max(la, lb) + 0.05) / (Math.min(la, lb) + 0.05); }

    function fromJson(d) {
        var p = d.palettes;
        // acento: tono 50 (como el azul eléctrico); si el texto blanco encima no se lee, tono 40
        var accent = tone(p, "primary", 50);
        if (contrast("#ffffff", accent) < 3.0) accent = tone(p, "primary", 40);
        var accent2 = tone(p, "tertiary", 50);
        if (contrast("#ffffff", accent2) < 3.0) accent2 = tone(p, "tertiary", 40);
        var glass = tone(p, "primary", 10);
        // texto: claro; si el contraste con el cristal es bajo, se aclara hasta blanco
        var text = tone(p, "neutral", 95), dim = tone(p, "neutral_variant", 80), mute = tone(p, "neutral_variant", 60);
        if (contrast(text, glass) < 7) text = "#ffffff";
        if (contrast(dim, glass) < 4.5) dim = tone(p, "neutral_variant", 90);
        if (contrast(mute, glass) < 3) mute = tone(p, "neutral_variant", 70);
        return {
            source: d.image || "",
            accent: accent, accent2: accent2,
            bg: tone(p, "primary", 5), glass: glass, glassHi: tone(p, "primary", 25),
            stroke: tone(p, "primary", 70),
            text: text, textDim: dim, textMute: mute
        };
    }

    Process {
        id: proc
        property string img: ""
        stdout: StdioCollector { id: out }
        stderr: StdioCollector { id: err }
        onExited: function (code) {
            root.busy = false;
            if (code === 127) { root.available = false; root.error = "Matugen no está instalado"; return; }
            if (code !== 0) { root.error = "Matugen no pudo leer la imagen"; return; }
            try {
                var c = root.fromJson(JSON.parse(out.text));
                root.colors = c;
                root.image = proc.img;
                if (Config.canWrite) Quickshell.execDetached(["sh", "-c", 'mkdir -p "$(dirname "$1")" && printf "%s\\n" "$2" > "$1"',
                                         "sh", root.cacheFile, JSON.stringify({ image: proc.img, colors: c })]);
            } catch (e) { root.error = "Respuesta de Matugen no válida"; }
            if (root._pending) root.update(root._pending);
        }
    }

    Process {
        id: accentProc
        function start() {
            if (Settings.accentHex === "") { root.accentColors = null; return; }
            running = false;
            command = ["matugen", "color", "hex", Settings.accentHex, "-m", "dark", "--json", "hex", "--dry-run", "--quiet"];
            running = true;
        }
        stdout: StdioCollector { id: accOut }
        onExited: function (code) {
            if (code !== 0) { root.accentColors = null; return; }
            try { root.accentColors = root.fromJson(JSON.parse(accOut.text)); } catch (e) { root.accentColors = null; }
        }
    }

    // ¿está matugen instalado? (para mostrarlo en ajustes)
    Process {
        running: true
        command: ["sh", "-c", "command -v matugen"]
        onExited: function (code) { root.available = code === 0; }
    }

    FileView {
        path: root.cacheFile
        printErrors: false
        onLoaded: {
            try { var o = JSON.parse(text()); if (o.colors && o.image) { root.colors = o.colors; root.image = o.image; } } catch (e) {}
            root._cacheRead = true;
            if (root._pending) root.update(root._pending);
        }
        onLoadFailed: { root._cacheRead = true; if (root._pending) root.update(root._pending); }
    }
}
