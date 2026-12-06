import QtQuick
import qs.theme
import qs.services
import qs.widgets

// Dock inferior flotante y centrado: apps fijadas + apps abiertas, zoom al pasar
// el cursor, indicador de app abierta y etiqueta. El zoom y la etiqueta crecen
// hacia arriba dentro de `tipRoom`, sin mover el resto del escritorio.
Item {
    id: dock
    required property var m
    readonly property bool powerOpen: ShellState.powerOpen
    readonly property bool menuOpen: ShellState.appMenuOpen
    // hay algo flotando sobre el dock (la ventana debe aceptar clics en toda su área)
    readonly property bool popupOpen: powerOpen || menuOpen

    readonly property var pinned: {
        var slots = Config.dockSlots.slice();
        slots.push({ action: "power", label: "Energía" });     // energía, siempre al final
        return Apps.resolve(slots);
    }
    property int maxW: 100000                  // ancho disponible: las apps abiertas que no caben se omiten
    readonly property var extraAll: Apps.extraRunning(pinned.map(function (i) { return i.entry; }))
    readonly property var extra: extraAll.slice(0, Math.max(0, Math.floor((maxW - 2 * m.dockPad - m.cpx(14) - pinned.length * cell) / cell)))
    readonly property var items: pinned.concat(extra)
    property int hoverIndex: -1

    readonly property int cell: m.dockIcon + m.cpx(8)
    readonly property int bodyW: items.length * cell + (extra.length > 0 ? m.cpx(14) : 0) + 2 * m.dockPad
    readonly property int menuH: powerOpen ? power.implicitHeight + m.gap
                               : menuOpen ? appMenu.implicitHeight + m.gap : 0

    implicitWidth: Math.max(bodyW, powerOpen ? power.implicitWidth : 0, menuOpen ? appMenu.implicitWidth : 0)
    implicitHeight: m.dockH + Math.max(m.tipRoom, menuH)
    property alias body: body

    Keys.onPressed: function (e) { if (dock.powerOpen) e.accepted = power.key(e.key); else if (dock.menuOpen && e.key === Qt.Key_Escape) { ShellState.close(); e.accepted = true; } }

    PowerMenu {
        id: power
        m: dock.m
        visible: dock.powerOpen
        anchors { right: body.right; bottom: body.top; bottomMargin: m.gap }
        onDone: ShellState.close()
    }

    // menú contextual (clic derecho en un icono), centrado sobre el icono
    AppMenu {
        id: appMenu
        m: dock.m
        visible: dock.menuOpen
        item: ShellState.appMenu ? ShellState.appMenu.item : null
        anchors { bottom: body.top; bottomMargin: m.gap }
        x: ShellState.appMenu ? Math.max(0, Math.min(dock.width - width, body.x + ShellState.appMenu.x - width / 2)) : 0
        onDone: ShellState.close()
    }

    Glass {
        id: body
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom }
        width: dock.bodyW
        height: m.dockH
        radius: m.c(12, 16, 20)
        glow: true

        Row {
            anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: m.dockPad }
            spacing: 0
            Repeater {
                model: dock.items
                delegate: Item {
                    id: cellItem
                    required property var modelData
                    required property int index
                    readonly property int dist: dock.hoverIndex < 0 ? 99 : Math.abs(index - dock.hoverIndex)
                    readonly property real zoom: dist === 0 ? 1.28 : dist === 1 ? 1.12 : 1.0
                    readonly property bool running: modelData.entry ? Apps.windowsOf(modelData.entry).length > 0 : !!modelData.cls
                    width: dock.cell + (index === dock.pinned.length && dock.extra.length > 0 ? m.cpx(14) : 0)
                    height: m.dockIcon

                    // separador antes de las apps abiertas no fijadas
                    Rectangle {
                        visible: index === dock.pinned.length && dock.extra.length > 0
                        width: 1; height: parent.height * 0.7
                        anchors { left: parent.left; leftMargin: m.cpx(6); verticalCenter: parent.verticalCenter }
                        color: Theme.stroke
                    }

                    // resplandor de selección
                    Rectangle {
                        anchors.centerIn: icon
                        width: icon.width + 10; height: width; radius: width * 0.3
                        color: Theme.accentSoft
                        opacity: cellItem.dist === 0 ? 1 : 0
                        scale: cellItem.zoom
                        Behavior on opacity { NumberAnimation { duration: Theme.animFast } }
                    }
                    AppIcon {
                        id: icon
                        item: cellItem.modelData
                        size: m.dockIcon
                        anchors { right: parent.right; rightMargin: m.cpx(4); bottom: parent.bottom }
                        transformOrigin: Item.Bottom
                        scale: cellItem.zoom
                        Behavior on scale { NumberAnimation { duration: Theme.animFast; easing.type: Easing.OutCubic } }
                    }
                    // indicador de app abierta
                    Rectangle {
                        visible: cellItem.running
                        width: m.c(10, 12, 14); height: 3; radius: 1.5
                        color: Theme.accent
                        anchors { horizontalCenter: icon.horizontalCenter; top: icon.bottom; topMargin: Math.max(2, m.dockPad / 2 - 1) }
                    }
                    // etiqueta
                    Glass {
                        visible: cellItem.dist === 0 && !dock.popupOpen
                        anchors { horizontalCenter: icon.horizontalCenter; bottom: icon.top; bottomMargin: m.dockIcon * 0.3 + 4 }
                        width: tip.implicitWidth + 16; height: tip.implicitHeight + 8
                        radius: 8
                        Txt { id: tip; anchors.centerIn: parent; text: cellItem.modelData.label; font.pixelSize: m.barFsSm }
                    }
                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: dock.hoverIndex = cellItem.index
                        onExited: if (dock.hoverIndex === cellItem.index) dock.hoverIndex = -1
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: function (ev) {
                            var it = cellItem.modelData;
                            if (ev.button === Qt.RightButton) {
                                // solo apps (no acciones internas) tienen menú
                                if (it.action) return;
                                var c = icon.mapToItem(body, icon.width / 2, 0);
                                if (ShellState.appMenuOpen && ShellState.appMenu.item.key === it.key) ShellState.close();
                                else ShellState.openAppMenu(it, c.x);
                            } else {
                                if (dock.popupOpen && it.action !== "power") ShellState.close();
                                Apps.activate(it);
                            }
                        }
                    }
                }
            }
        }
    }
}
