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
    // SUSEJ_DEMO=sysmon → abre el monitor desplegable (compacto)
    Timer {
        running: (Quickshell.env("SUSEJ_DEMO") || "") === "sysmon"
        interval: 300
        onTriggered: ShellState.sysmonOpen = true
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
