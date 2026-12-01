pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme

// SUSEJ — fondos de pantalla: lista las imágenes disponibles y recuerda la elegida.
// Carpetas: fondos de la shell, /usr/share/backgrounds/susej y las del usuario.
// Elección guardada en ~/.config/susej/wallpaper (una ruta por línea).
Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME") || ""
    readonly property string bundled: ("" + Qt.resolvedUrl("../assets/wallpapers")).replace(/^file:\/\//, "")
    readonly property var dirs: [
        root.bundled,
        "/usr/share/backgrounds/susej",
        root.home + "/Imágenes/Fondos",
        root.home + "/Pictures/Wallpapers"
    ]
    readonly property string userDir: root.home + "/Imágenes/Fondos"
    readonly property string defaultPath: root.bundled + "/susej-noche.png"
    readonly property string stateFile: root.home + "/.config/susej/wallpaper"

    property var list: []          // rutas absolutas
    // prioridad: variable de entorno > elección guardada > fondo por defecto
    property string current: Quickshell.env("SUSEJ_WALLPAPER") || ""

    function url(p) { return p.indexOf("/") === 0 ? "file://" + p : p; }

    function set(p) {
        root.current = p;
        Quickshell.execDetached(["sh", "-c", 'mkdir -p "$(dirname "$1")" && printf "%s\\n" "$2" > "$1"',
                                 "sh", root.stateFile, p]);
    }

    function refresh() { lister.running = false; lister.running = true; }

    FileView {
        id: saved
        path: root.stateFile
        printErrors: false
        onLoaded: {
            var p = saved.text().trim();
            if (root.current === "" && p !== "") root.current = p;
        }
        onLoadFailed: if (root.current === "") root.current = root.defaultPath
    }
    // si no hay archivo guardado ni variable, se usa el por defecto
    Timer { interval: 400; running: true; onTriggered: if (root.current === "") root.current = root.defaultPath }

    Process {
        id: lister
        running: true
        command: ["sh", "-c",
            'for d in "$@"; do [ -d "$d" ] && find "$d" -maxdepth 1 -type f \\( -iname "*.png" -o -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.webp" \\); done 2>/dev/null | sort -u',
            "sh"].concat(root.dirs)
        stdout: StdioCollector {
            onStreamFinished: root.list = text.split("\n").filter(function (l) { return l !== ""; })
        }
    }
}
