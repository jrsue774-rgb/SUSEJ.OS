pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland

// SUSEJ — escritorios virtuales de Hyprland (sincronizados por IPC).
// Fuera de Hyprland (vista previa en KDE) `available` es false y la barra
// muestra 1-4 marcados como simulación, solo para probar el diseño.
Singleton {
    id: root

    readonly property bool available: (Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE") || "") !== ""
    readonly property int focused: available && Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : 1

    // lista de ids a mostrar: mínimo 1..4, más cualquier escritorio existente mayor
    readonly property var ids: {
        var s = [1, 2, 3, 4];
        if (available) {
            var ws = Hyprland.workspaces.values;
            for (var i = 0; i < ws.length; i++)
                if (ws[i].id > 0 && s.indexOf(ws[i].id) < 0) s.push(ws[i].id);
        }
        return s.sort(function (a, b) { return a - b; });
    }

    function occupied(id) {
        if (!available) return false;
        var ws = Hyprland.workspaces.values;
        for (var i = 0; i < ws.length; i++)
            if (ws[i].id === id) return (ws[i].toplevels && ws[i].toplevels.values.length > 0);
        return false;
    }

    // Hyprland 0.57 con config Lua: dispatchers hl.dsp.*
    function go(id)    { if (available) Hyprland.dispatch("hl.dsp.focus({workspace=" + id + "})"); }
    function newDesk() { if (available) Hyprland.dispatch("hl.dsp.focus({workspace=\"emptynm\"})"); }
}
