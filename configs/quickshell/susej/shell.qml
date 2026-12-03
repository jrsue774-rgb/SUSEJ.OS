//@ pragma UseQApplication
//@ pragma IconTheme Papirus-Dark
import QtQuick
import Quickshell
import qs.theme
import qs.modules.shell
import qs.services

// susej-shell — escritorio de SUSEJ para Hyprland (Quickshell 0.3).
// Real: una ScreenShell por pantalla.  Desarrollo: SUSEJ_PREVIEW=… → ventana de vista previa.
ShellRoot {
    // crea el servicio del lanzador al arrancar (registra el IPC de Super+D)
    readonly property var _launcher: Launcher

    // primera vez: app de bienvenida (no en la vista previa)
    Timer {
        interval: 2500
        running: Settings.loaded && !Settings.welcomed && !Config.isPreview
        onTriggered: if (ShellState.panel === "") ShellState.panel = "welcome"
    }

    Variants {
        model: Config.isPreview ? [] : Quickshell.screens
        delegate: ScreenShell {}
    }
    Loader {
        active: Config.isPreview
        sourceComponent: PreviewWindow {}
    }
}
