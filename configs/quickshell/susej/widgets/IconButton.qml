import QtQuick
import qs.theme

// Botón redondo de icono con estados hover, foco (Tab) y desactivado.
Rectangle {
    id: b
    property string icon: ""
    property int size: 32
    property color tint: Theme.textDim
    property bool filled: false
    signal clicked()
    width: size; height: size; implicitWidth: size; implicitHeight: size
    radius: size / 2
    opacity: enabled ? 1 : 0.35
    activeFocusOnTab: true
    color: filled ? (ma.containsMouse ? Qt.lighter(Theme.accent, 1.12) : Theme.accent) : ma.containsMouse ? Theme.glassHi : "transparent"
    border.width: activeFocus ? 2 : 0
    border.color: Theme.strokeHi
    Behavior on color { ColorAnimation { duration: 150 } }
    Keys.onReturnPressed: clicked()
    Keys.onSpacePressed: clicked()
    Ico { anchors.centerIn: parent; name: b.icon; font.pixelSize: b.size * 0.52; color: b.filled ? "white" : ma.containsMouse ? Theme.text : b.tint }
    MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: b.clicked() }
}
