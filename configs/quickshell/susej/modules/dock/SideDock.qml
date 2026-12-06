import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.widgets

// Dock lateral izquierdo: el ÚNICO dock en pantallas con alto ≥ 700 (Metrics.railVisible).
// Apps fijadas (Config.railSlots: navegación, música, papelera…), apps abiertas no fijadas
// tras un separador y Energía al final. Indicador de app abierta a la izquierda; clic
// enfoca la ventana (o lanza la app); clic derecho: menú con «Nueva ventana» y «Cerrar».
// Con etiquetas en pantallas grandes, solo iconos en las demás.
Item {
    id: rail
    required property var m
    property int maxH: 10000                       // alto disponible (las apps abiertas que no caben se omiten)
    readonly property bool powerOpen: ShellState.powerOpen && m.railVisible
    readonly property bool menuOpen: ShellState.appMenuOpen && m.railVisible
    readonly property bool popupOpen: powerOpen || menuOpen

    readonly property var slots: Apps.resolve(Config.railSlots)
    readonly property var pinned: slots.filter(function (i) { return i.action !== "power"; })
    readonly property var powerItem: slots.filter(function (i) { return i.action === "power"; })
    readonly property var extraAll: Apps.extraRunning(pinned.map(function (i) { return i.entry; }))

    readonly property int pad: m.cpx(10)
    readonly property int spacing: m.cpx(6)
    readonly property int cellH: m.railIcon + (m.railLabels ? m.barFsSm + 7 : 0) + m.cpx(12)
    readonly property int sepH: m.cpx(9)
    // cuántas apps abiertas caben sin pasar del alto disponible
    readonly property int room: Math.floor((maxH - 2 * pad - (pinned.length + powerItem.length) * (cellH + spacing) - sepH - spacing) / (cellH + spacing))
    readonly property var extra: extraAll.slice(0, Math.max(0, room))
    readonly property var items: pinned.concat(extra.length > 0 ? [{ sep: true, key: "sep" }] : []).concat(extra).concat(powerItem)

    implicitWidth: m.railW + (popupOpen ? m.gap + (powerOpen ? power.implicitWidth : appMenu.implicitWidth) : 0)
    implicitHeight: body.implicitHeight
    property alias body: body

    Glass {
        id: body
        width: m.railW
        implicitHeight: col.implicitHeight + 2 * rail.pad
        radius: m.barRadius

        ColumnLayout {
            id: col
            anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: rail.pad }
            spacing: rail.spacing

            Repeater {
                model: rail.items
                delegate: Item {
                    id: cell
                    required property var modelData
                    readonly property bool isSep: modelData.sep === true
                    readonly property bool running: !isSep && !modelData.action && Apps.windowsOfItem(modelData).length > 0
                    readonly property bool sel: !isSep && (ma.containsMouse || (modelData.action === "power" && rail.powerOpen)
                                                || (rail.menuOpen && ShellState.appMenu.item.key === modelData.key))
                    Layout.preferredWidth: m.railW - m.cpx(12)
                    Layout.preferredHeight: isSep ? rail.sepH : rail.cellH

                    Rectangle {   // separador antes de las apps abiertas no fijadas
                        visible: cell.isSep
                        anchors.centerIn: parent
                        width: parent.width * 0.6; height: 1
                        color: Theme.stroke
                    }
                    Rectangle {
                        visible: !cell.isSep
                        anchors.fill: parent
                        radius: m.cpx(12)
                        color: cell.sel ? Theme.glassHi : "transparent"
                        border.width: cell.sel ? 1 : 0
                        border.color: Theme.strokeHi
                        Behavior on color { ColorAnimation { duration: Theme.animFast } }
                    }
                    // a la izquierda: indicador de app abierta (o de energía abierta)
                    Rectangle {
                        visible: cell.running || (cell.modelData.action === "power" && rail.powerOpen)
                        width: 3; radius: 1.5; height: parent.height * (cell.sel ? 0.5 : 0.32)
                        anchors { left: parent.left; leftMargin: -m.cpx(6) + 1; verticalCenter: parent.verticalCenter }
                        color: cell.modelData.action === "power" ? Theme.danger : Theme.accent
                        Behavior on height { NumberAnimation { duration: Theme.animFast } }
                    }
                    ColumnLayout {
                        id: inner
                        visible: !cell.isSep
                        anchors.centerIn: parent
                        spacing: m.cpx(3)
                        AppIcon {
                            id: icon
                            Layout.alignment: Qt.AlignHCenter
                            item: cell.isSep ? null : cell.modelData
                            size: m.railIcon
                        }
                        Txt {
                            visible: m.railLabels
                            Layout.alignment: Qt.AlignHCenter
                            Layout.maximumWidth: m.railW - m.cpx(16)
                            text: cell.isSep ? "" : cell.modelData.label
                            elide: Text.ElideRight
                            font.pixelSize: m.barFsSm
                            color: cell.modelData.action === "power" ? "#ff7a93" : Theme.textDim
                            horizontalAlignment: Text.AlignHCenter
                        }
                    }
                    MouseArea {
                        id: ma
                        enabled: !cell.isSep
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: function (ev) {
                            var it = cell.modelData;
                            if (ev.button === Qt.RightButton) {
                                if (it.action) return;              // solo las apps tienen menú
                                var c = cell.mapToItem(rail, 0, cell.height / 2);
                                if (rail.menuOpen && ShellState.appMenu.item.key === it.key) ShellState.close();
                                else ShellState.openAppMenu(it, c.y);   // en el lateral, «x» guarda la altura
                            } else {
                                if (rail.popupOpen && it.action !== "power") ShellState.close();
                                Apps.activate(it);
                            }
                        }
                    }
                }
            }
        }
    }

    Keys.onPressed: function (e) {
        if (rail.powerOpen) e.accepted = power.key(e.key);
        else if (rail.menuOpen && e.key === Qt.Key_Escape) { ShellState.close(); e.accepted = true; }
    }

    PowerMenu {
        id: power
        m: rail.m
        visible: rail.powerOpen
        anchors { left: body.right; leftMargin: m.gap; bottom: body.bottom }
        onDone: ShellState.close()
    }

    // menú contextual a la derecha del icono pulsado
    AppMenu {
        id: appMenu
        m: rail.m
        visible: rail.menuOpen
        item: ShellState.appMenu ? ShellState.appMenu.item : null
        anchors { left: body.right; leftMargin: m.gap }
        y: ShellState.appMenu ? Math.max(0, Math.min(rail.height - height, ShellState.appMenu.x - height / 2)) : 0
        onDone: ShellState.close()
    }
}
