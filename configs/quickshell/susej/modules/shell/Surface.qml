import QtQuick
import Quickshell
import qs.theme
import qs.modules.desktop
import qs.modules.bar
import qs.modules.dock
import qs.modules.sysmon
import qs.modules.notif
import qs.modules.launcher
import qs.modules.quick
import qs.modules.calendar
import qs.services
import qs.widgets

// Composición completa de UNA pantalla como Item (usada por la vista previa).
// En Hyprland real las mismas piezas van en ventanas layer-shell (ScreenShell).
Item {
    id: s
    Metrics { id: met; w: s.width; h: s.height }
    property alias metrics: met

    DesktopLayer {
        anchors.fill: parent
        m: met
        reserveBottom: met.dockH + met.margin
    }
    // vista previa: SUSEJ_DEMO_FS=1 simula una ventana en pantalla completa (barra y dock ocultos);
    // SUSEJ_DEMO_FS=reveal, además, la barra mostrada encima (como al tocar el borde o Super+Esc)
    readonly property string demoFs: Quickshell.env("SUSEJ_DEMO_FS") || ""
    Rectangle {
        visible: s.demoFs !== ""
        anchors.fill: parent
        color: "#16181d"
        Rectangle { anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top; height: 38; color: "#23262d" }
        Txt { anchors.centerIn: parent; text: "Ventana en pantalla completa (Super + F)"; font.pixelSize: 22; color: "#9aa0ad" }
    }
    Bar {
        id: bar
        visible: s.demoFs === "" || s.demoFs === "reveal"
        m: met
        anchors { top: parent.top; left: parent.left; right: parent.right; margins: met.margin }
        onStatsClicked: ShellState.toggle("sysmon")
        onWallpaperClicked: ShellState.toggle("wallpaper")
        onBellClicked: ShellState.toggle("notifs")
        onQuickClicked: ShellState.toggle("quick")
    }
    Dock {
        visible: s.demoFs === ""
        m: met
        maxW: s.width - 2 * met.margin
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: met.margin }
    }

    // monitor desplegable
    Loader {
        active: ShellState.sysmonOpen
        anchors { right: parent.right; rightMargin: met.margin; top: bar.bottom; topMargin: met.gap }
        sourceComponent: SysMonPanel {
            m: met
            closable: true
            width: Math.min(implicitWidth, s.width - 2 * met.margin)
            maxHeight: s.height - bar.y - bar.height - met.dockH - 3 * met.margin
            onCloseRequested: ShellState.close()
        }
    }

    // avisos emergentes y centro de notificaciones (arriba a la derecha)
    NotifPopups {
        m: met
        z: 10
        anchors { right: parent.right; rightMargin: met.margin; top: bar.bottom; topMargin: met.gap }
    }
    Loader {
        active: ShellState.notifsOpen
        anchors { right: parent.right; rightMargin: met.margin; top: bar.bottom; topMargin: met.gap }
        sourceComponent: NotifCenter {
            m: met
            maxHeight: s.height - bar.y - bar.height - met.dockH - 3 * met.margin
            onCloseRequested: ShellState.close()
        }
    }

    // calendario
    Loader {
        active: ShellState.calendarOpen
        anchors { right: parent.right; rightMargin: met.margin; top: bar.bottom; topMargin: met.gap }
        sourceComponent: CalendarPanel { m: met; onCloseRequested: ShellState.close() }
    }

    // controles rápidos
    Loader {
        active: ShellState.quickOpen
        anchors { right: parent.right; rightMargin: met.margin; top: bar.bottom; topMargin: met.gap }
        sourceComponent: QuickPanel {
            m: met
            maxHeight: s.height - bar.y - bar.height - met.dockH - 3 * met.margin
            onCloseRequested: ShellState.close()
        }
    }

    // lanzador de apps (encima de todo)
    Loader {
        active: ShellState.launcherOpen
        anchors.fill: parent
        z: 20
        sourceComponent: LauncherOverlay {
            m: met
            onCloseRequested: ShellState.close()
        }
    }

    // paneles a pantalla completa (carrusel de fondos…)
    Loader {
        active: ShellState.overlayOpen
        anchors.fill: parent
        z: 20
        sourceComponent: Overlays { m: met }
    }
}
