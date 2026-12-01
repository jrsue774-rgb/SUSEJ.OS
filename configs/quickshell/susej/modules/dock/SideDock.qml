import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.widgets

// Dock lateral izquierdo (navegación). Con etiquetas en pantallas grandes,
// solo iconos en medianas; en compactas no se muestra (sus funciones van al dock).
Item {
    id: rail
    required property var m
    readonly property bool powerOpen: ShellState.powerOpen && m.railVisible
    readonly property var items: Apps.resolve(Config.railSlots)

    implicitWidth: m.railW + (powerOpen ? power.implicitWidth + m.gap : 0)
    implicitHeight: body.implicitHeight
    property alias body: body

    Connections {
        target: Apps
        function onPowerRequested() { if (m.railVisible) ShellState.toggle("power"); }
    }

    Glass {
        id: body
        width: m.railW
        implicitHeight: col.implicitHeight + 2 * m.cpx(10)
        radius: m.barRadius

        ColumnLayout {
            id: col
            anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: m.cpx(10) }
            spacing: m.cpx(6)

            Repeater {
                model: rail.items
                delegate: Rectangle {
                    id: cell
                    required property var modelData
                    readonly property bool sel: ma.containsMouse || (modelData.action === "power" && rail.powerOpen)
                    Layout.preferredWidth: m.railW - m.cpx(12)
                    Layout.preferredHeight: inner.implicitHeight + m.cpx(12)
                    radius: m.cpx(12)
                    color: sel ? Theme.glassHi : "transparent"
                    border.width: sel ? 1 : 0
                    border.color: Theme.strokeHi
                    Behavior on color { ColorAnimation { duration: Theme.animFast } }
                    // barra de acento a la izquierda al seleccionar
                    Rectangle {
                        visible: cell.sel
                        width: 3; radius: 1.5; height: parent.height * 0.5
                        anchors { left: parent.left; leftMargin: -m.cpx(6); verticalCenter: parent.verticalCenter }
                        color: cell.modelData.action === "power" ? Theme.danger : Theme.accent
                    }
                    ColumnLayout {
                        id: inner
                        anchors.centerIn: parent
                        spacing: m.cpx(3)
                        AppIcon {
                            Layout.alignment: Qt.AlignHCenter
                            item: cell.modelData
                            size: m.railIcon
                        }
                        Txt {
                            visible: m.railLabels
                            Layout.alignment: Qt.AlignHCenter
                            Layout.maximumWidth: m.railW - m.cpx(16)
                            text: cell.modelData.label
                            font.pixelSize: m.barFsSm
                            color: cell.modelData.action === "power" ? "#ff7a93" : Theme.textDim
                            horizontalAlignment: Text.AlignHCenter
                        }
                    }
                    Clickable { id: ma; anchors.fill: parent; onClicked: Apps.activate(cell.modelData) }
                }
            }
        }
    }

    PowerMenu {
        id: power
        m: rail.m
        visible: rail.powerOpen
        anchors { left: body.right; leftMargin: m.gap; bottom: body.bottom }
        onDone: ShellState.close()
    }
}
