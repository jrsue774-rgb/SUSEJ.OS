import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.widgets

// Selector de fondos: cuadrícula de miniaturas; clic = aplicar y guardar.
// Abre desde el botón de la barra o con clic derecho en el escritorio.
Glass {
    id: wp
    required property var m
    property int maxWidth: 720
    property int maxHeight: 520
    signal closeRequested()

    readonly property int pad: m.compact ? 10 : m.px(16)
    readonly property int cols: Math.max(2, Math.min(4, Math.floor((width - 2 * pad) / (m.compact ? 150 : m.px(190)))))
    readonly property int cellW: Math.floor((width - 2 * pad - (cols - 1) * spacingG) / cols)
    readonly property int cellH: Math.round(cellW * 9 / 16)
    readonly property int spacingG: m.compact ? 8 : m.px(12)
    readonly property int rows: Math.max(1, Math.ceil(Wallpapers.list.length / cols))
    readonly property int gridH: rows * cellH + (rows - 1) * spacingG

    width: Math.min(maxWidth, m.compact ? 560 : m.px(760))
    implicitHeight: Math.min(maxHeight, header.height + gridH + footer.height + 2 * pad + 2 * spacingG)
    radius: m.radius
    glow: true
    color: Qt.rgba(0.03, 0.05, 0.16, 0.97)   // casi opaco: el reloj no se transparenta

    Component.onCompleted: Wallpapers.refresh()

    RowLayout {
        id: header
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: wp.pad }
        spacing: 8
        Ico { name: "image"; font.pixelSize: m.iconSz; color: Theme.accent }
        Txt { text: "Fondo de pantalla"; font.pixelSize: m.fsLg; font.weight: Font.DemiBold; Layout.fillWidth: true }
        Rectangle {
            Layout.preferredWidth: 26; Layout.preferredHeight: 26; radius: 13
            color: closeMa.containsMouse ? Theme.glassHi : "transparent"
            Ico { anchors.centerIn: parent; name: "close"; font.pixelSize: m.iconSz; color: Theme.textDim }
            Clickable { id: closeMa; anchors.fill: parent; onClicked: wp.closeRequested() }
        }
    }

    Flickable {
        id: flick
        anchors { left: parent.left; right: parent.right; top: header.bottom; bottom: footer.top
                  leftMargin: wp.pad; rightMargin: wp.pad; topMargin: wp.spacingG; bottomMargin: wp.spacingG }
        contentHeight: wp.gridH
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        Grid {
            columns: wp.cols
            spacing: wp.spacingG
            Repeater {
                model: Wallpapers.list
                delegate: Item {
                    id: cell
                    required property string modelData
                    readonly property bool sel: modelData === Wallpapers.current
                    width: wp.cellW; height: wp.cellH

                    Rectangle {
                        anchors.fill: parent
                        radius: 10
                        color: Theme.bg
                        clip: true
                        Image {
                            anchors.fill: parent
                            anchors.margins: 2
                            source: Wallpapers.url(cell.modelData)
                            fillMode: Image.PreserveAspectCrop
                            sourceSize.width: 320
                            asynchronous: true
                        }
                    }
                    Rectangle {   // borde: acento si está elegido, claro al pasar el cursor
                        anchors.fill: parent
                        radius: 10
                        color: "transparent"
                        border.width: cell.sel ? 3 : (ma.containsMouse ? 2 : 1)
                        border.color: cell.sel ? Theme.accent : (ma.containsMouse ? Theme.strokeHi : Theme.stroke)
                    }
                    Rectangle {
                        visible: cell.sel
                        anchors { right: parent.right; top: parent.top; margins: 6 }
                        width: 22; height: 22; radius: 11
                        color: Theme.accent
                        Ico { anchors.centerIn: parent; name: "check"; font.pixelSize: 14; color: "white" }
                    }
                    Rectangle {   // nombre del archivo
                        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 2 }
                        height: name.implicitHeight + 6
                        radius: 8
                        color: Qt.rgba(0, 0, 0, 0.45)
                        visible: ma.containsMouse || cell.sel
                        Txt {
                            id: name
                            anchors { fill: parent; leftMargin: 8; rightMargin: 8 }
                            text: cell.modelData.split("/").pop().replace(/\.[^.]+$/, "")
                            font.pixelSize: m.fsSm
                        }
                    }
                    Clickable { id: ma; anchors.fill: parent; onClicked: Wallpapers.set(cell.modelData) }
                }
            }
        }
    }

    Txt {
        id: footer
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: wp.pad }
        text: Wallpapers.list.length === 0 ? "No se encontraron imágenes." : "Añade tus imágenes (png, jpg, webp) en ~/Pictures/Wallpapers"
        font.pixelSize: m.fsSm
        color: Theme.textMute
    }
}
