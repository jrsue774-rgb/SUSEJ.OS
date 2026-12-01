import QtQuick
import qs.theme

// Fondo de pantalla (estático por defecto).
Rectangle {
    color: Theme.bg
    Image {
        anchors.fill: parent
        source: Config.wallpaper
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: true
        sourceSize.width: 2560
    }
}
