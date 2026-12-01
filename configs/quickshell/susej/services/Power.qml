pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import qs.theme

// SUSEJ — acciones de energía. En la vista previa NO se ejecutan (solo se registran),
// para no apagar el equipo de desarrollo por accidente.
Singleton {
    readonly property var actions: [
        { id: "lock",     label: "Bloquear",       glyph: "lock" },
        { id: "logout",   label: "Cerrar sesión",  glyph: "logout" },
        { id: "reboot",   label: "Reiniciar",      glyph: "reboot" },
        { id: "poweroff", label: "Apagar",         glyph: "power" }
    ]

    function run(id) {
        if (Config.isPreview) { console.log("SUSEJ (vista previa) acción de energía ignorada:", id); return; }
        if (id === "lock") Quickshell.execDetached(["hyprlock"]);
        else if (id === "logout") Hyprland.dispatch("hl.dsp.exit()");
        else if (id === "reboot") Quickshell.execDetached(["systemctl", "reboot"]);
        else if (id === "poweroff") Quickshell.execDetached(["systemctl", "poweroff"]);
    }
}
