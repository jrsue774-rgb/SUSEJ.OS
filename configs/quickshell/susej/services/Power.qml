pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.theme

// SUSEJ — acciones de energía. En la vista previa NO se ejecutan (solo se registran),
// para no apagar el equipo de desarrollo por accidente.
Singleton {
    id: root
    readonly property string script: ("" + Qt.resolvedUrl("../scripts/susej-power")).replace(/^file:\/\//, "")

    // colores del tema para la pantalla de bloqueo (scripts/susej-lock los lee)
    readonly property string lockColors: {
        function h(c) { return ("" + c).replace("#", "").slice(-6); }
        return "$accent = rgb(" + h(Theme.accent) + ")\n$text = rgb(" + h(Theme.text) + ")\n$dim = rgb(" + h(Theme.textDim) + ")\n$panel = rgba(" + h(Theme.glassBase) + "cc)\n";
    }
    onLockColorsChanged: saveColors.restart()
    Timer {
        id: saveColors
        interval: 1200; running: true        // tras la transición de colores
        onTriggered: if (Config.canWrite) Quickshell.execDetached(["sh", "-c", 'printf "%s" "$1" > "${XDG_RUNTIME_DIR:-/tmp}/susej-lock-colors.conf"', "sh", root.lockColors])
    }
    // bloqueo automático por inactividad (desactivado por defecto)
    IdleMonitor {
        enabled: Settings.autoLock > 0 && !Config.isPreview
        timeout: Math.max(1, Settings.autoLock) * 60
        respectInhibitors: true              // un vídeo a pantalla completa lo evita
        onIsIdleChanged: if (isIdle) root.run("lock")
    }

    readonly property var actions: [
        { id: "lock",     label: "Bloquear",       glyph: "lock" },
        { id: "logout",   label: "Cerrar sesión",  glyph: "logout" },
        { id: "suspend",  label: "Suspender",     glyph: "moon" },
        { id: "reboot",   label: "Reiniciar",      glyph: "reboot" },
        { id: "poweroff", label: "Apagar",         glyph: "power" }
    ].filter(function (a) { return a.id !== "suspend" || !root.vm; })     // suspender una VM la deja colgada
    readonly property bool vm: Quickshell.env("SUSEJ_VM") === "1"

    // registro de /tmp/susej-power.log (acción y código de salida): lo escribe el script
    function run(id) {
        if (Config.isPreview) { console.log("SUSEJ (vista previa) acción de energía ignorada:", id); return; }
        console.log("SUSEJ energía:", id);
        Quickshell.execDetached([root.script, id]);
    }
}
