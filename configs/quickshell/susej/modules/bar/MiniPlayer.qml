import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.widgets

// Mini reproductor MPRIS de la barra. Sin reproductor: aviso discreto.
// `level`: 2 = completo, 1 = solo título + play, 0 = solo botón.
Item {
    id: mp
    required property var m
    property int level: 2
    readonly property int artSz: Math.round(m.barH * 0.7)

    implicitWidth: row.implicitWidth + 2 * pad
    readonly property int pad: m.c(6, 8, 10)

    // clic en la carátula o el título → panel multimedia
    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: ShellState.toggle("media") }

    RowLayout {
        id: row
        anchors.centerIn: parent
        spacing: m.c(6, 8, 10)

        // carátula
        Rectangle {
            visible: mp.level >= 1
            Layout.preferredWidth: mp.artSz; Layout.preferredHeight: mp.artSz
            radius: m.c(6, 7, 8)
            color: Theme.glassHi
            clip: true
            Image {
                anchors.fill: parent
                source: Media.art
                fillMode: Image.PreserveAspectCrop
                visible: status === Image.Ready
                asynchronous: true
                sourceSize.width: 96
            }
            Ico { anchors.centerIn: parent; name: "music"; visible: Media.art === ""; color: Theme.textDim; font.pixelSize: m.barIcon }
        }
        Column {
            id: info
            visible: mp.level >= 1
            readonly property int maxW: mp.level >= 2 ? m.cpx(170) : m.cpx(110)
            Layout.preferredWidth: Math.min(maxW, Math.max(t1.implicitWidth, t2.visible ? t2.implicitWidth : 0))
            spacing: -1
            Txt {
                id: t1
                width: info.width
                text: Media.active ? Media.title : "Sin reproducción"
                font.pixelSize: m.barFs
                color: Media.active ? Theme.text : Theme.textMute
            }
            Txt {
                id: t2
                visible: mp.level >= 2 && Media.artist !== ""
                width: info.width
                text: Media.artist
                font.pixelSize: m.barFsSm
                color: Theme.textDim
            }
        }
        // controles
        Ico {
            visible: mp.level >= 2 && Media.active
            name: "prev"; font.pixelSize: m.barIcon - 2; color: prevMa.containsMouse ? Theme.text : Theme.textDim
            Clickable { id: prevMa; anchors.fill: parent; anchors.margins: -6; onClicked: Media.prev() }
        }
        Rectangle {
            visible: Media.active || mp.level === 0
            Layout.preferredWidth: Math.round(m.barH * 0.7); Layout.preferredHeight: Layout.preferredWidth
            radius: width / 2
            color: Theme.accent
            Rectangle { z: -1; anchors.centerIn: parent; width: parent.width + 8; height: width; radius: width / 2; color: Theme.accentSoft }
            Ico {
                anchors.centerIn: parent
                anchors.horizontalCenterOffset: Media.playing ? 0 : 1
                name: Media.active ? (Media.playing ? "pause" : "play") : "music"
                font.pixelSize: m.barIcon - 4; color: "white"
            }
            Clickable { anchors.fill: parent; onClicked: Media.toggle() }
        }
        Ico {
            visible: mp.level >= 2 && Media.active
            name: "next"; font.pixelSize: m.barIcon - 2; color: nextMa.containsMouse ? Theme.text : Theme.textDim
            Clickable { id: nextMa; anchors.fill: parent; anchors.margins: -6; onClicked: Media.next() }
        }
    }
}
