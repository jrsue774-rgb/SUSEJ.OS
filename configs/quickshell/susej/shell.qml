//@ pragma UseQApplication
//@ pragma IconTheme Papirus-Dark
import QtQuick
import Quickshell
import qs.theme
import qs.modules.shell

// susej-shell — escritorio de SUSEJ para Hyprland (Quickshell 0.3).
// Real: una ScreenShell por pantalla.  Desarrollo: SUSEJ_PREVIEW=… → ventana de vista previa.
ShellRoot {
    Variants {
        model: Config.isPreview ? [] : Quickshell.screens
        delegate: ScreenShell {}
    }
    Loader {
        active: Config.isPreview
        sourceComponent: PreviewWindow {}
    }
}
