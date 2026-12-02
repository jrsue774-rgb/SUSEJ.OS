import QtQuick
import Quickshell
import qs.theme
import qs.widgets

// Icono de app (tema de iconos) o glifo dentro de una baldosa de cristal.
Item {
    id: ai
    property var item
    property int size: 48

    width: size; height: size

    Image {
        anchors.fill: parent
        visible: ai.item && ai.item.entry
        source: ai.item && ai.item.entry ? Quickshell.iconPath(ai.item.entry.icon, "application-x-executable") : ""
        sourceSize: Qt.size(ai.size * 2, ai.size * 2)
        smooth: true
        asynchronous: true
    }
    Rectangle {
        anchors.fill: parent
        visible: ai.item && !ai.item.entry
        radius: ai.size * 0.26
        gradient: Gradient {
            orientation: Gradient.Vertical
            GradientStop { position: 0; color: ai.item && ai.item.action === "power" ? Theme.dangerTile : Theme.glassHiBase }
            GradientStop { position: 1; color: ai.item && ai.item.action === "power" ? "#1d0710" : Theme.glassBase }
        }
        border.width: 1
        border.color: Theme.stroke
        Ico {
            anchors.centerIn: parent
            name: ai.item ? ai.item.glyph : ""
            font.pixelSize: ai.size * 0.52
            color: ai.item && ai.item.action === "power" ? Theme.danger : Theme.text
        }
    }
}
