import QtQuick
import Quickshell
import qs.theme
import qs.services

// Vista previa para desarrollo (KDE u otro escritorio): toda la shell dentro
// de una ventana normal.
//   SUSEJ_PREVIEW=auto       → sigue el tamaño de la ventana (redimensionar = probar responsive)
//   SUSEJ_PREVIEW=1366x768   → tamaño lógico fijo, escalado para verse en la ventana
//   SUSEJ_SHOT=/ruta.png     → guarda una captura de la superficie y sale
FloatingWindow {
    id: win
    readonly property var fixed: {
        var mm = /^(\d+)x(\d+)$/.exec(Config.preview);
        return mm ? { w: parseInt(mm[1]), h: parseInt(mm[2]) } : null;
    }
    readonly property string shot: Quickshell.env("SUSEJ_SHOT") || ""

    title: "SUSEJ — vista previa " + (fixed ? fixed.w + "×" + fixed.h : "auto")
    implicitWidth: fixed ? Math.min(fixed.w, 1200) : 1280
    implicitHeight: fixed ? Math.round(implicitWidth * fixed.h / fixed.w) : 720
    color: "black"

    Surface {
        id: surface
        width: win.fixed ? win.fixed.w : win.width
        height: win.fixed ? win.fixed.h : win.height
        transformOrigin: Item.TopLeft
        scale: win.fixed ? Math.min(win.width / win.fixed.w, win.height / win.fixed.h) : 1
    }

    // SUSEJ_DEMO=power → abre el menú de energía (para capturas de prueba)
    Timer {
        running: (Quickshell.env("SUSEJ_DEMO") || "") === "power"
        interval: 1500
        onTriggered: Apps.powerRequested()
    }
    // SUSEJ_DEMO=sysmon|wallpaper → abre ese panel;  SUSEJ_DEMO=appmenu → menú de la 2.ª app del dock
    Timer {
        readonly property string demo: Quickshell.env("SUSEJ_DEMO") || ""
        running: demo === "sysmon" || demo === "appmenu" || demo === "quick" || ShellState.overlays.indexOf(demo) >= 0
        interval: 300
        onTriggered: {
            if (demo !== "appmenu") { ShellState.panel = demo; return; }
            var it = Apps.resolve([Config.dockSlots[2]])[0];
            if (!it) return;
            var sd = surface.sideDock;           // con dock lateral: altura del 4.º icono (Terminal)
            ShellState.openAppMenu(it, surface.metrics.railVisible ? sd.pad + 3 * (sd.cellH + sd.spacing) + sd.cellH / 2 : surface.width / 2);
        }
    }
    // SUSEJ_DEMO=notif → 3 avisos de prueba;  notifcenter → avisos + centro abierto;  dnd → centro con «No molestar»
    Timer {
        readonly property string demo: Quickshell.env("SUSEJ_DEMO") || ""
        running: demo === "notif" || demo === "notifcenter" || demo === "dnd"
        interval: 400
        onTriggered: {
            Notifs.demo();
            if (demo === "notifcenter") ShellState.panel = "notifs";
            if (demo === "dnd") { Notifs.dnd = true; ShellState.panel = "notifs"; }
        }
    }
    // SUSEJ_DEMO=launcher → abre el lanzador (SUSEJ_DEMO_QUERY=texto, SUSEJ_DEMO_MOVE=n pasos →)
    Timer {
        running: (Quickshell.env("SUSEJ_DEMO") || "") === "launcher"
        interval: 300
        onTriggered: ShellState.panel = "launcher"
    }
    // SUSEJ_DEMO_SETWP=/ruta/imagen → a los 2 s cambia el fondo (prueba de la transición de colores)
    Timer {
        running: (Quickshell.env("SUSEJ_DEMO_SETWP") || "") !== ""
        interval: 2000
        onTriggered: Wallpapers.set(Quickshell.env("SUSEJ_DEMO_SETWP"))
    }
    // SUSEJ_DEMO=calendar → calendario
    Timer {
        running: (Quickshell.env("SUSEJ_DEMO") || "") === "calendar"
        interval: 300
        onTriggered: ShellState.panel = "calendar"
    }
    // SUSEJ_DEMO=quick → controles rápidos
    Timer {
        running: (Quickshell.env("SUSEJ_DEMO") || "") === "quick"
        interval: 300
        onTriggered: ShellState.panel = "quick"
    }
    // SUSEJ_DEMO=quick-actions → abre el panel y llama a cada acción (pruebas con herramientas simuladas)
    Timer {
        running: (Quickshell.env("SUSEJ_DEMO") || "") === "quick-actions"
        interval: 1500
        onTriggered: {
            ShellState.panel = "quick";
            Quick.setVolume(0.3); Quick.toggleMute(); Quick.setBrightness(40); Quick.setBrightness(0);
            Quick.setWifi(false); Quick.setWifi(true); Quick.rescan();
            Quick.connect("Oficina: planta 2", "clave secreta"); Quick.disconnect("Casa SUSEJ");
            Quick.setBluetooth(false); Quick.setBluetooth(true);
        }
    }
    // SUSEJ_DEMO_CLOCK=geometrico → a los 2 s cambia el estilo del reloj (prueba de la transición)
    Timer {
        running: (Quickshell.env("SUSEJ_DEMO_CLOCK") || "") !== ""
        interval: 2000
        onTriggered: Settings.setClockStyle(Quickshell.env("SUSEJ_DEMO_CLOCK"))
    }
    // SUSEJ_DEMO_SCREENS=2 → simula una segunda pantalla (otra copia completa, fuera de la vista)
    Loader {
        active: Quickshell.env("SUSEJ_DEMO_SCREENS") === "2"
        sourceComponent: Surface { x: -5000; width: surface.width; height: surface.height }
    }
    // SUSEJ_DEMO_STATE=1 → registra qué panel se abre o se cierra
    Connections {
        target: ShellState
        enabled: Quickshell.env("SUSEJ_DEMO_STATE") === "1"
        function onPanelChanged() { console.log("SUSEJ panel:", ShellState.panel === "" ? "(ninguno)" : ShellState.panel); }
    }
    // SUSEJ_DEMO=night → controles rápidos con el modo noche encendido, cambio de temperatura y apagado a los 4 s
    Timer {
        property int n: 0
        running: (Quickshell.env("SUSEJ_DEMO") || "") === "night"
        interval: 1200; repeat: n < 4
        onTriggered: { n++; if (n === 1) ShellState.panel = "quick"; else if (n === 2) Night.toggle(); else if (n === 3) Night.setTemp(3500); else if (n === 5) Night.toggle(); }
    }
    // SUSEJ_DEMO=power-sysmon → abre el monitor y luego energía (energía debe cerrar el monitor)
    Timer {
        running: (Quickshell.env("SUSEJ_DEMO") || "") === "power-sysmon"
        interval: 300
        onTriggered: { ShellState.panel = "sysmon"; Apps.powerRequested(); }
    }

    Timer {
        running: win.shot !== ""
        interval: parseInt(Quickshell.env("SUSEJ_SHOT_DELAY") || "3500")
        onTriggered: surface.grabToImage(function (r) {
            console.log("SUSEJ captura:", win.shot, r.saveToFile(win.shot));
            Qt.quit();
        }, Qt.size(surface.width, surface.height))
    }
}
