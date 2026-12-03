pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme

// SUSEJ — historial del portapapeles (cliphist). Guardar lo copiado necesita un vigilante
// (`wl-paste --watch`, lanzado por hyprland.lua) que duerme hasta que se copia algo.
// La lista se lee solo al abrir el panel; las miniaturas van a $XDG_RUNTIME_DIR/susej-clip.
Singleton {
    id: root
    property var items: []             // [{ id, text, image }]  image = ruta de miniatura o ""
    property bool available: true
    property bool loaded: false
    readonly property string dir: (Quickshell.env("XDG_RUNTIME_DIR") || "/tmp") + "/susej-clip"

    function refresh() { if (!lister.running) lister.running = true; }
    function copy(id) { Quickshell.execDetached(["sh", "-c", 'printf "%s\\t" "$1" | cliphist decode | wl-copy', "sh", "" + id]); }
    function remove(id) { act.command = ["sh", "-c", 'printf "%s\\t" "$1" | cliphist delete; rm -f "$2/$1"', "sh", "" + id, root.dir]; act.running = true; }
    function wipe() { act.command = ["sh", "-c", 'cliphist wipe; rm -rf "$1"', "sh", root.dir]; act.running = true; }

    Process { id: act; onExited: root.refresh() }
    Process {
        id: lister
        command: ["sh", "-c", `
            command -v cliphist >/dev/null && command -v wl-copy >/dev/null || exit 9
            umask 077; mkdir -p "$1"
            cliphist list | head -n 50 | while IFS= read -r l; do
                id=$(printf '%s' "$l" | cut -f1)
                case "$l" in *"[[ binary data"*png*|*"[[ binary data"*jp*g*|*"[[ binary data"*webp*|*"[[ binary data"*bmp*)
                    [ -s "$1/$id" ] || printf '%s\\t' "$id" | cliphist decode > "$1/$id" 2>/dev/null ;;
                esac
                printf '%s\\n' "$l"
            done`, "sh", root.dir]
        stdout: StdioCollector { id: out }
        onExited: function (code) {
            root.available = code !== 9;
            root.items = out.text.split("\n").filter(function (l) { return l.indexOf("\t") > 0; }).map(function (l) {
                var id = l.slice(0, l.indexOf("\t")), t = l.slice(l.indexOf("\t") + 1);
                var im = /^\[\[ binary data (.+) (png|jpe?g|webp|bmp) (\d+x\d+) \]\]$/.exec(t);
                return { id: id, image: im ? root.dir + "/" + id : "", text: im ? "Imagen " + im[2].toUpperCase() + " · " + im[3].replace("x", "×") + " · " + im[1] : t };
            });
            root.loaded = true;
        }
    }
}
