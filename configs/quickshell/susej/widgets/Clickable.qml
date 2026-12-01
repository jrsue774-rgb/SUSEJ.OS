import QtQuick
import qs.theme

// Zona interactiva con hover. Usar como hijo: anchors.fill: parent
MouseArea {
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
}
