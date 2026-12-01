import QtQuick
import qs.theme

// Interruptor SUSEJ (encendido/apagado). `toggled()` al hacer clic.
Rectangle {
    id: tg
    property bool checked: false
    property bool enabled: true
    property color onColor: Theme.accent
    signal toggled()

    implicitWidth: 38; implicitHeight: 22
    radius: height / 2
    opacity: enabled ? 1 : 0.4
    color: checked ? onColor : Qt.rgba(1, 1, 1, 0.12)
    Behavior on color { ColorAnimation { duration: Theme.animFast } }
    Rectangle {
        width: 16; height: 16; radius: 8; color: "white"
        anchors.verticalCenter: parent.verticalCenter
        x: tg.checked ? parent.width - width - 3 : 3
        Behavior on x { NumberAnimation { duration: Theme.animFast } }
    }
    MouseArea {
        anchors.fill: parent
        enabled: tg.enabled
        cursorShape: Qt.PointingHandCursor
        onClicked: tg.toggled()
    }
}
