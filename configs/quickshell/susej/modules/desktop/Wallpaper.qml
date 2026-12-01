import QtQuick
import qs.theme
import qs.services

// Fondo de pantalla (estático por defecto).
Rectangle {
    color: Theme.bg
    Image {
        anchors.fill: parent
        source: Wallpapers.current !== "" ? Wallpapers.url(Wallpapers.current) : ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: true
        sourceSize.width: 2560
    }
}
