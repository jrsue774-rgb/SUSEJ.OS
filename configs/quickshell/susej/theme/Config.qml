pragma Singleton

import QtQuick
import Quickshell

// SUSEJ — opciones de usuario (por ahora fijas; se moverán a un JSON editable).
Singleton {
    readonly property string brand: "SUSEJ"
    readonly property string tagline: "Linux for a greater future"
    readonly property string motto: "Dream  •  Build  •  Explore"

    // Dock (el único, abajo y centrado): cada hueco es una acción interna o una lista de apps
    // candidatas (se usa la primera instalada; si no hay ninguna, el hueco no aparece).
    // Energía va siempre al final; las apps abiertas no fijadas, tras un separador.
    readonly property var dockSlots: [
        { action: "launcher", label: "Aplicaciones" },
        { action: "home", label: "Inicio" },
        { apps: ["thunar", "org.kde.dolphin", "org.gnome.Nautilus", "pcmanfm"], label: "Archivos" },
        { apps: ["kitty", "org.kde.konsole", "foot", "Alacritty"], label: "Terminal" },
        { apps: ["firefox", "chromium", "brave-browser", "org.mozilla.firefox"], label: "Navegador" },
        { apps: ["steam", "net.lutris.Lutris", "com.heroicgameslauncher.hgl"], label: "Juegos" },
        { apps: ["code", "code-oss", "codium", "org.kde.kate", "org.gnome.TextEditor"], label: "Editor" },
        { apps: ["spotify", "org.gnome.Rhythmbox3", "io.bassi.Amberol", "mpv", "vlc"], label: "Música" },
        { action: "trash", label: "Papelera" }
    ]

    readonly property bool use24h: false
    readonly property string locale: "es_ES"

    // fondo: lo gestiona services/Wallpapers (selector en la barra / clic derecho en el escritorio)

    // modo vista previa (desarrollo en KDE): "1366x768", "auto" o vacío
    readonly property string preview: Quickshell.env("SUSEJ_PREVIEW") || ""
    readonly property bool isPreview: preview !== ""
    // en la vista previa no se escribe estado en $HOME salvo que se pida (pruebas con HOME temporal)
    readonly property bool canWrite: !isPreview || Quickshell.env("SUSEJ_PREVIEW_WRITE") === "1"
}
