pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme

// SUSEJ — estado compartido de la interfaz.
// Solo un panel flotante abierto a la vez, para que nunca se tapen entre sí:
//   "" | "sysmon" (monitor desplegable, compacto) | "power" | "wallpaper" | "appmenu" | "notifs" | "launcher" | "quick" | "calendar"
Singleton {
    id: st
    property string panel: ""
    readonly property bool sysmonOpen: panel === "sysmon"
    readonly property bool powerOpen: panel === "power"
    readonly property bool wallpaperOpen: panel === "wallpaper"
    readonly property bool notifsOpen: panel === "notifs"
    readonly property bool launcherOpen: panel === "launcher"
    readonly property bool quickOpen: panel === "quick"
    readonly property bool calendarOpen: panel === "calendar"

    // paneles a pantalla completa (modules/shell/Overlays.qml)
    readonly property var overlays: ["wallpaper", "themes", "media", "capture", "clipboard", "windows", "weather", "welcome", "install"]
    readonly property bool overlayOpen: overlays.indexOf(panel) >= 0

    // menú contextual de una app del dock: { item, x } (x = centro del icono en el dock)
    property var appMenu: null
    readonly property bool appMenuOpen: panel === "appmenu" && appMenu !== null

    // atajos de Hyprland:  qs ipc -p <carpeta> call panel toggle clipboard
    IpcHandler {
        target: "panel"
        function toggle(name: string): void { st.toggle(name); }
        function close(): void { st.close(); }
    }

    // un handler por panel:  qs ipc -p <carpeta> call quick toggle   (también open / close)
    component PanelIpc: IpcHandler {
        required property string name
        target: name
        function toggle(): void { st.toggle(name); }
        function open(): void { st.panel = name; }
        function close(): void { if (st.panel === name) st.close(); }
    }
    PanelIpc { name: "quick" }          // Super+A
    PanelIpc { name: "wallpaper" }      // Super+W
    PanelIpc { name: "notifs" }         // Super+N
    PanelIpc { name: "sysmon" }         // Super+M
    PanelIpc { name: "power" }          // Super+X
    // Super+Esc: en pantalla completa, muestra / oculta la barra (sin efecto fuera de ella)
    property bool barReveal: false
    IpcHandler { target: "bar"; function toggle(): void { st.barReveal = !st.barReveal; } }
    IpcHandler { target: "sysmondesk"; function toggle(): void { Settings.toggleSysmon(); } }   // Super+Shift+M

    // Super+Tab: abre la vista de ventanas; si ya está abierta, pasa a la siguiente
    signal nextWindow()
    IpcHandler { target: "windows"; function next(): void { if (st.panel === "windows") st.nextWindow(); else st.panel = "windows"; } }

    function toggle(name) { panel = (panel === name) ? "" : name; }
    function close() { panel = ""; }
    function openAppMenu(item, x) { appMenu = { item: item, x: x }; panel = "appmenu"; }
}
