import QtQuick
import qs.theme
import qs.services

// Fondo de pantalla con fundido: la imagen anterior se mantiene hasta que la nueva
// está cargada (sin pantallazo vacío al cambiar de fondo).
Rectangle {
    id: wpRoot
    color: Theme.bg
    readonly property string src: Wallpapers.current !== "" ? Wallpapers.url(Wallpapers.current) : ""
    property bool frontIsA: true

    onSrcChanged: {
        var next = frontIsA ? imgB : imgA;
        next.source = src;
    }

    Image {
        id: imgA
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: true
        sourceSize.width: 2560
        opacity: wpRoot.frontIsA ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: Theme.anim ? 450 : 0 } }
        onStatusChanged: if (status === Image.Ready && !wpRoot.frontIsA && source == wpRoot.src) wpRoot.frontIsA = true
    }
    Image {
        id: imgB
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: true
        sourceSize.width: 2560
        opacity: wpRoot.frontIsA ? 0 : 1
        Behavior on opacity { NumberAnimation { duration: Theme.anim ? 450 : 0 } }
        onStatusChanged: if (status === Image.Ready && wpRoot.frontIsA && source == wpRoot.src) wpRoot.frontIsA = false
    }
    Component.onCompleted: if (src !== "") imgA.source = src
}
