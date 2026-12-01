pragma Singleton

import QtQuick
import Quickshell

// SUSEJ — opciones de usuario (por ahora fijas; se moverán a un JSON editable).
Singleton {
    readonly property string brand: "SUSEJ"
    readonly property string tagline: "Linux for a greater future"
    readonly property string motto: "Dream  •  Build  •  Explore"

    readonly property bool use24h: false
    readonly property string locale: "es_ES"

    // fondo: variable de entorno > ruta del sistema (ISO) > copia incluida en la shell
    readonly property string wallpaper: Quickshell.env("SUSEJ_WALLPAPER")
        || Qt.resolvedUrl("../assets/susej-noche.png")

    // modo vista previa (desarrollo en KDE): "1366x768", "auto" o vacío
    readonly property string preview: Quickshell.env("SUSEJ_PREVIEW") || ""
    readonly property bool isPreview: preview !== ""
}
