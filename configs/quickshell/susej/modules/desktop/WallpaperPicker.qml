import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.widgets

// Selector de fondos SUSEJ: carrusel deslizable. El fondo seleccionado va grande en el
// centro; los vecinos, más pequeños y atenuados. Moverse: arrastrar, rueda, ←/→ o clic
// en un vecino. Aplicar: clic en el central o Enter. Esc cierra.
// Fondos: los incluidos en la ISO y ~/Pictures/Wallpapers (la lista se actualiza sola).
Glass {
    id: wp
    required property var m
    property int maxWidth: 720
    property int maxHeight: 520
    signal closeRequested()

    readonly property int pad: m.compact ? 10 : m.px(16)
    width: Math.min(maxWidth, m.compact ? 620 : m.c(0, 760, 900))
    // tamaño del fondo central (16:9) y alto del carrusel
    readonly property int bigW: Math.round(Math.min(width * (m.compact ? 0.56 : 0.46), (maxHeight - 120) * 16 / 9))
    readonly property int bigH: Math.round(bigW * 9 / 16)
    implicitHeight: Math.min(maxHeight, header.height + bigH + 36 + info.implicitHeight + 3 * pad + 2 * m.gap)
    radius: m.radius
    glow: true
    color: Theme.panel

    readonly property int count: Wallpapers.list.length
    readonly property string selPath: count > 0 && view.currentIndex >= 0 ? Wallpapers.list[view.currentIndex] : ""
    function nameOf(p) { return p.split("/").pop().replace(/\.[^.]+$/, ""); }
    function apply() { if (selPath !== "") Wallpapers.set(selPath); }

    Component.onCompleted: Wallpapers.refresh()
    // al abrir (o al cambiar la lista) centrar el fondo actual
    function centerCurrent() {
        var i = Wallpapers.list.indexOf(Wallpapers.current);
        if (i >= 0) view.positionViewAtIndex(i, PathView.Center);
    }
    Connections { target: Wallpapers; function onListChanged() { Qt.callLater(wp.centerCurrent); } }

    focus: true
    Keys.onLeftPressed: view.decrementCurrentIndex()
    Keys.onRightPressed: view.incrementCurrentIndex()
    Keys.onReturnPressed: wp.apply()
    Keys.onEnterPressed: wp.apply()
    Keys.onEscapePressed: wp.closeRequested()

    RowLayout {
        id: header
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: wp.pad }
        spacing: 8
        Ico { name: "image"; font.pixelSize: m.iconSz; color: Theme.accent }
        Txt { text: "Fondo de pantalla"; font.pixelSize: m.fsLg; font.weight: Font.DemiBold; Layout.fillWidth: true }
        Txt { visible: wp.count > 0; text: (view.currentIndex + 1) + " / " + wp.count; font.pixelSize: m.fsSm; color: Theme.textMute }
        Rectangle {
            Layout.preferredWidth: 26; Layout.preferredHeight: 26; radius: 13
            color: closeMa.containsMouse ? Theme.glassHi : "transparent"
            Ico { anchors.centerIn: parent; name: "close"; font.pixelSize: m.iconSz; color: Theme.textDim }
            Clickable { id: closeMa; anchors.fill: parent; onClicked: wp.closeRequested() }
        }
    }

    // ------------------------------------------------ carrusel
    Item {
        id: stage
        anchors { left: parent.left; right: parent.right; top: header.bottom; topMargin: m.gap }
        height: wp.bigH + 36
        clip: true

        PathView {
            id: view
            anchors.fill: parent
            model: Wallpapers.list
            pathItemCount: Math.min(wp.count, m.compact ? 3 : 5)
            preferredHighlightBegin: 0.5
            preferredHighlightEnd: 0.5
            highlightRangeMode: PathView.StrictlyEnforceRange
            highlightMoveDuration: Theme.anim ? 260 : 0
            snapMode: PathView.SnapToItem
            interactive: wp.count > 1
            Component.onCompleted: wp.centerCurrent()

            path: Path {
                startX: -wp.bigW * 0.15; startY: stage.height / 2
                PathAttribute { name: "s"; value: 0.55 }
                PathAttribute { name: "o"; value: 0.35 }
                PathAttribute { name: "z"; value: 0 }
                PathLine { x: stage.width / 2; y: stage.height / 2 }
                PathAttribute { name: "s"; value: 1.0 }
                PathAttribute { name: "o"; value: 1.0 }
                PathAttribute { name: "z"; value: 10 }
                PathLine { x: stage.width + wp.bigW * 0.15; y: stage.height / 2 }
                PathAttribute { name: "s"; value: 0.55 }
                PathAttribute { name: "o"; value: 0.35 }
                PathAttribute { name: "z"; value: 0 }
            }

            delegate: Item {
                id: card
                required property string modelData
                required property int index
                readonly property bool isCenter: PathView.isCurrentItem
                readonly property bool isActive: modelData === Wallpapers.current
                width: wp.bigW; height: wp.bigH
                scale: PathView.s !== undefined ? PathView.s : 0.5
                opacity: PathView.o !== undefined ? PathView.o : 0
                z: PathView.z !== undefined ? PathView.z : 0

                Rectangle {
                    anchors.fill: parent
                    radius: 14
                    color: Theme.bg
                    clip: true
                    Image {
                        anchors.fill: parent
                        anchors.margins: 3
                        source: Wallpapers.url(card.modelData)
                        fillMode: Image.PreserveAspectCrop
                        sourceSize.width: 640
                        asynchronous: true
                    }
                }
                Rectangle {   // borde: acento en el central
                    anchors.fill: parent
                    radius: 14
                    color: "transparent"
                    border.width: card.isCenter ? 3 : 1
                    border.color: card.isCenter ? Theme.accent : Theme.stroke
                }
                Rectangle {   // check en el fondo aplicado
                    visible: card.isActive
                    anchors { right: parent.right; top: parent.top; margins: 10 }
                    width: 26; height: 26; radius: 13
                    color: Theme.accent
                    Ico { anchors.centerIn: parent; name: "check"; font.pixelSize: 16; color: "white" }
                }
                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (card.isCenter) wp.apply();
                        else view.currentIndex = card.index;
                    }
                }
            }
        }

        // rueda del ratón: un fondo por paso
        WheelHandler {
            acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
            onWheel: function (e) { if (e.angleDelta.y > 0 || e.angleDelta.x > 0) view.decrementCurrentIndex(); else view.incrementCurrentIndex(); }
        }

        // flechas laterales
        Repeater {
            model: [{ g: "chevLeft", left: true }, { g: "chevRight", left: false }]
            delegate: Rectangle {
                required property var modelData
                visible: wp.count > 1
                width: 34; height: 34; radius: 17
                anchors.verticalCenter: parent.verticalCenter
                x: modelData.left ? 8 : stage.width - width - 8
                z: 20
                color: arMa.containsMouse ? Theme.accent : Theme.panel
                border.width: 1; border.color: Theme.stroke
                Ico { anchors.centerIn: parent; name: modelData.g; font.pixelSize: 16; color: Theme.text }
                MouseArea {
                    id: arMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                    onClicked: modelData.left ? view.decrementCurrentIndex() : view.incrementCurrentIndex()
                }
            }
        }

        Column {
            anchors.centerIn: parent
            visible: wp.count === 0
            spacing: 4
            Ico { anchors.horizontalCenter: parent.horizontalCenter; name: "image"; font.pixelSize: 28; color: Theme.textMute }
            Txt { anchors.horizontalCenter: parent.horizontalCenter; text: "No se encontraron imágenes."; font.pixelSize: m.fs; color: Theme.textMute }
        }
    }

    // ------------------------------------------------ información y ayuda
    ColumnLayout {
        id: info
        anchors { left: parent.left; right: parent.right; top: stage.bottom; topMargin: m.gap; leftMargin: wp.pad; rightMargin: wp.pad }
        spacing: 2
        Txt {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: wp.selPath === "" ? "" : wp.nameOf(wp.selPath) + (wp.selPath === Wallpapers.current ? "  ·  fondo actual" : "")
            font.pixelSize: m.fs
            font.weight: Font.DemiBold
        }
        Txt {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: (m.compact ? "←/→ o rueda · Enter o clic para aplicar" : "Arrastra, usa la rueda o ←/→ · Enter o clic en el central para aplicar")
                  + "\nTus imágenes (png, jpg, webp) en ~/Pictures/Wallpapers aparecen solas"
            font.pixelSize: m.fsSm
            color: Theme.textMute
            wrapMode: Text.Wrap
        }
    }
}
