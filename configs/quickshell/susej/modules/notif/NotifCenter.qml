import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.widgets

// Centro de notificaciones (campana de la barra): historial, «No molestar» y limpiar.
Glass {
    id: nc
    required property var m
    property int maxHeight: 600
    signal closeRequested()

    readonly property int pad: m.c(10, 12, 14)
    width: m.compact ? Math.min(310, m.w - 2 * m.margin) : m.c(0, 350, 390)
    implicitHeight: Math.min(maxHeight, header.implicitHeight + dndRow.implicitHeight + listH + 4 * pad)
    readonly property int listH: Notifs.history.length === 0 ? empty.implicitHeight + 30 : list.contentHeight
    radius: m.radius
    glow: true
    color: Qt.rgba(0.03, 0.05, 0.16, 0.97)

    RowLayout {
        id: header
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: nc.pad }
        spacing: 8
        Ico { name: "bell"; font.pixelSize: m.barIcon + 2; color: Theme.accent }
        Txt { text: "Notificaciones"; font.pixelSize: m.barFs + 3; font.weight: Font.DemiBold; Layout.fillWidth: true }
        // limpiar todo
        Rectangle {
            visible: Notifs.history.length > 0
            Layout.preferredHeight: 24; Layout.preferredWidth: clr.implicitWidth + 16
            radius: 12
            color: clrMa.containsMouse ? Theme.glassHi : "transparent"
            border.width: 1; border.color: Theme.stroke
            Txt { id: clr; anchors.centerIn: parent; text: "Limpiar todo"; font.pixelSize: m.barFsSm; color: Theme.textDim }
            Clickable { id: clrMa; anchors.fill: parent; onClicked: Notifs.clearAll() }
        }
        Rectangle {
            Layout.preferredWidth: 24; Layout.preferredHeight: 24; radius: 12
            color: closeMa.containsMouse ? Theme.glassHi : "transparent"
            Ico { anchors.centerIn: parent; name: "close"; font.pixelSize: m.barIcon; color: Theme.textDim }
            Clickable { id: closeMa; anchors.fill: parent; onClicked: nc.closeRequested() }
        }
    }

    // «No molestar»
    Rectangle {
        id: dndRow
        anchors { left: parent.left; right: parent.right; top: header.bottom; margins: nc.pad }
        implicitHeight: dndInner.implicitHeight + 14
        radius: m.barRadius
        color: Notifs.dnd ? Qt.rgba(0.54, 0.24, 1, 0.18) : Theme.glassHi
        border.width: 1; border.color: Notifs.dnd ? Theme.accent2 : Theme.stroke
        RowLayout {
            id: dndInner
            anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; leftMargin: 10; rightMargin: 10 }
            spacing: 8
            Ico { name: Notifs.dnd ? "bellOff" : "moon"; font.pixelSize: m.barIcon; color: Notifs.dnd ? Theme.accent2 : Theme.textDim }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0
                Txt { text: "No molestar"; font.pixelSize: m.barFs; font.weight: Font.Medium }
                Txt {
                    Layout.fillWidth: true
                    text: Notifs.dnd ? "Solo se muestran avisos críticos" : "Los avisos aparecen en pantalla"
                    font.pixelSize: m.barFsSm; color: Theme.textMute
                }
            }
            // interruptor
            Rectangle {
                Layout.preferredWidth: 38; Layout.preferredHeight: 22; radius: 11
                color: Notifs.dnd ? Theme.accent2 : Qt.rgba(1, 1, 1, 0.12)
                Behavior on color { ColorAnimation { duration: Theme.animFast } }
                Rectangle {
                    width: 16; height: 16; radius: 8; color: "white"
                    anchors.verticalCenter: parent.verticalCenter
                    x: Notifs.dnd ? parent.width - width - 3 : 3
                    Behavior on x { NumberAnimation { duration: Theme.animFast } }
                }
            }
        }
        Clickable { anchors.fill: parent; onClicked: Notifs.setDnd(!Notifs.dnd) }
    }

    // historial
    ListView {
        id: list
        anchors { left: parent.left; right: parent.right; top: dndRow.bottom; bottom: parent.bottom; margins: nc.pad }
        clip: true
        spacing: m.gap
        boundsBehavior: Flickable.StopAtBounds
        model: Notifs.history
        delegate: NotifCard {
            required property var modelData
            m: nc.m
            width: list.width
            entry: modelData
        }
    }
    ColumnLayout {
        id: empty
        visible: Notifs.history.length === 0
        anchors { horizontalCenter: parent.horizontalCenter; top: dndRow.bottom; topMargin: nc.pad + 12 }
        spacing: 4
        Ico { Layout.alignment: Qt.AlignHCenter; name: "bell"; font.pixelSize: 28; color: Theme.textMute }
        Txt { Layout.alignment: Qt.AlignHCenter; text: "Sin notificaciones"; font.pixelSize: m.barFs; color: Theme.textMute }
    }
}
