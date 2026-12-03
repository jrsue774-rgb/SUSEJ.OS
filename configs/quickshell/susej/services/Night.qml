pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme

// SUSEJ — modo noche con hyprsunset. El proceso solo existe con el modo encendido;
// al apagarlo termina y Hyprland recupera los colores normales.
Singleton {
    id: root
    property bool on: false
    property int temp: 4200            // kelvin
    property bool available: false
    property string error: ""
    readonly property bool dryRun: Config.isPreview && Quickshell.env("SUSEJ_QS_ACTIONS") !== "1"

    function toggle() { root.error = ""; root.on = !root.on; }
    function setTemp(k) {
        root.temp = Math.round(k / 100) * 100;
        if (proc.running) Quickshell.execDetached(["hyprctl", "hyprsunset", "temperature", "" + root.temp]);
    }
    onOnChanged: {
        if (root.dryRun) { console.log("SUSEJ (vista previa) modo noche:", root.on); return; }
        if (root.on) proc.command = ["hyprsunset", "-t", "" + root.temp];
        proc.running = root.on;
    }
    Process {
        id: proc
        onExited: if (root.on) { root.on = false; root.error = "hyprsunset se cerró: esta pantalla puede no admitir el cambio de color."; }
    }
    Process {
        running: ShellState.quickOpen
        command: ["sh", "-c", "command -v hyprsunset"]
        onExited: function (code) { root.available = code === 0 && (Apps.hypr || Config.isPreview); }
    }
}
