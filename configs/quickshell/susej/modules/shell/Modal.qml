import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.widgets

// Ventana modal SUSEJ: cristal centrado con icono, título, cerrar y contenido con scroll.
// Esc o clic fuera cierran. Nunca supera el hueco entre la barra y el dock.
Item {
    id: md
    required property var m
    property string icon: ""
    property string title: ""
    property string subtitle: ""
    property int maxW: 620
    property alias header: extra.data         // controles a la derecha del título
    property alias flick: flick
    default property alias content: body.data
    readonly property int pad: m.c(16, 18, 20)
    readonly property int maxH: height - 2 * (Math.max(m.barH, m.dockH) + 2 * m.margin + m.gap)
    signal closeRequested()

    Keys.onEscapePressed: closeRequested()
    MouseArea { anchors.fill: parent; onClicked: md.closeRequested() }

    Glass {
        anchors.centerIn: parent
        width: Math.min(md.maxW, md.width - 2 * m.margin - 8)
        height: Math.min(md.maxH, head.implicitHeight + body.implicitHeight + 3 * md.pad)
        radius: m.radius
        glow: true
        color: Theme.panel
        Behavior on height { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons }

        RowLayout {
            id: head
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: md.pad }
            spacing: 12
            Rectangle {
                Layout.preferredWidth: 36; Layout.preferredHeight: 36; radius: 11
                color: Theme.accentSoft
                Ico { anchors.centerIn: parent; name: md.icon; font.pixelSize: 19; color: Theme.accent }
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0
                Txt { Layout.fillWidth: true; text: md.title; font.pixelSize: m.fsLg; font.weight: Font.DemiBold }
                Txt { Layout.fillWidth: true; visible: text !== ""; text: md.subtitle; font.pixelSize: m.fsSm; color: Theme.textDim }
            }
            Row { id: extra; spacing: 8 }
            IconButton { icon: "close"; onClicked: md.closeRequested() }
        }
        Flickable {
            id: flick
            anchors { left: parent.left; right: parent.right; top: head.bottom; bottom: parent.bottom; margins: md.pad }
            contentHeight: body.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            ColumnLayout { id: body; width: flick.width; spacing: m.c(10, 12, 14) }
        }
        Rectangle {   // indicador de scroll
            visible: flick.contentHeight > flick.height + 1
            x: parent.width - 8; width: 3; radius: 2; color: Theme.strokeHi
            y: flick.y + flick.visibleArea.yPosition * flick.height
            height: Math.max(20, flick.visibleArea.heightRatio * flick.height)
        }
    }
}
