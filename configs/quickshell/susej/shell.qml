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

    Variants {
        model: Config.isPreview ? [] : Quickshell.screens
        delegate: ScreenShell {}
    }
    Loader {
        active: Config.isPreview
        sourceComponent: PreviewWindow {}
    }
}
