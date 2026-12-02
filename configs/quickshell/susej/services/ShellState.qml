pragma Singleton

import QtQuick
import Quickshell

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

    // menú contextual de una app del dock: { item, x } (x = centro del icono en el dock)
    property var appMenu: null
    readonly property bool appMenuOpen: panel === "appmenu" && appMenu !== null

    function toggle(name) { panel = (panel === name) ? "" : name; }
    function close() { panel = ""; }
    function openAppMenu(item, x) { appMenu = { item: item, x: x }; panel = "appmenu"; }
}
