import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.widgets

// Escritorios de Hyprland: actual resaltado, ocupado con punto, «+» crea uno nuevo.
RowLayout {
    id: ws
    required property var m
    spacing: m.compact ? 2 : m.px(4)
    readonly property int cell: m.compact ? m.barH - 6 : m.px(32)

    Repeater {
        // en compacto solo 1-4 + el actual si es mayor, para no desbordar
        model: m.compact ? Desk.ids.filter(function (i) { return i <= 4 || i === Desk.focused; }) : Desk.ids
        delegate: Rectangle {
            required property int modelData
            readonly property bool cur: modelData === Desk.focused
            Layout.preferredWidth: ws.cell
            Layout.preferredHeight: ws.cell
            radius: m.compact ? 7 : m.px(9)
            color: cur ? Theme.accent : (hover.containsMouse ? Theme.glassHi : "transparent")
            border.width: cur ? 0 : 1
            border.color: cur ? "transparent" : (hover.containsMouse ? Theme.stroke : "transparent")
            Behavior on color { ColorAnimation { duration: Theme.animFast } }
            // halo del escritorio actual
            Rectangle {
                visible: cur; z: -1; anchors.centerIn: parent
                width: parent.width + 8; height: parent.height + 8; radius: parent.radius + 4
                color: Qt.rgba(0.18, 0.48, 1, 0.25)
            }
            Txt {
                anchors.centerIn: parent
                text: modelData
                font.pixelSize: m.barFs
                font.weight: cur ? Font.DemiBold : Font.Normal
                color: cur ? "white" : Theme.textDim
            }
            Rectangle {   // escritorio con ventanas
                visible: !cur && Desk.occupied(modelData)
                width: 4; height: 4; radius: 2; color: Theme.accent
                anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 2 }
            }
            Clickable { id: hover; anchors.fill: parent; onClicked: Desk.go(modelData) }
        }
    }
    Rectangle {
        visible: !m.compact
        Layout.preferredWidth: ws.cell; Layout.preferredHeight: ws.cell
        radius: m.px(9)
        color: plus.containsMouse ? Theme.glassHi : "transparent"
        Ico { anchors.centerIn: parent; name: "plus"; font.pixelSize: m.barFs; color: Theme.textDim }
        Clickable { id: plus; anchors.fill: parent; onClicked: Desk.newDesk() }
    }
}
