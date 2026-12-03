import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.widgets
import qs.modules.shell

// Panel multimedia: carátula, título, artista, progreso, controles (MPRIS) y espectro (CAVA).
Modal {
    id: mp
    icon: "music"; title: "Multimedia"
    subtitle: Media.active ? (Media.player.identity || "Reproductor") : ""
    maxW: 560
    readonly property var p: Media.player
    function fmt(s) {
        if (!(s >= 0)) return "0:00";
        s = Math.floor(s);
        return Math.floor(s / 60) + ":" + ("0" + s % 60).slice(-2);
    }
    function demoState() { return Media.title + " | " + fmt(Media.position) + "/" + fmt(Media.length) + " | sonando " + Media.playing + " | barras " + Cava.levels.length; }
    function toggle() { Media.toggle(); }
    function next() { Media.next(); }
    Keys.onSpacePressed: Media.toggle()
    Keys.onLeftPressed: Media.prev()
    Keys.onRightPressed: Media.next()

    // MPRIS no avisa del avance: se pregunta una vez por segundo con el panel abierto
    Timer { interval: 1000; repeat: true; running: Media.playing; onTriggered: Media.player.positionChanged() }

    Empty {
        visible: !Media.active
        icon: "music"; fs: mp.m.fs
        title: "No hay ningún reproductor abierto"
        text: "Reproduce algo en Firefox, mpv u otra app compatible y aparecerá aquí."
    }
    RowLayout {
        visible: Media.active
        Layout.fillWidth: true
        spacing: mp.m.c(14, 18, 20)
        Rectangle {
            Layout.preferredWidth: mp.m.compact ? 116 : 148; Layout.preferredHeight: Layout.preferredWidth
            Layout.alignment: Qt.AlignTop
            radius: mp.m.barRadius
            color: Theme.a(Theme.glassHiBase, 0.6)
            border.width: 1; border.color: Theme.stroke
            Ico { anchors.centerIn: parent; visible: art.status !== Image.Ready; name: "music"; font.pixelSize: 48; color: Theme.textMute }
            Image { id: art; anchors { fill: parent; margins: 2 } source: Media.art; sourceSize.width: 320; fillMode: Image.PreserveAspectCrop; asynchronous: true }
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4
            Txt { Layout.fillWidth: true; text: Media.title; font.pixelSize: mp.m.fsLg + 2; font.weight: Font.DemiBold; wrapMode: Text.Wrap; maximumLineCount: 2 }
            Txt { Layout.fillWidth: true; text: Media.artist; font.pixelSize: mp.m.fs; color: Theme.textDim }
            Slider {
                Layout.fillWidth: true; Layout.topMargin: 6
                enabled: Media.length > 0 && Media.player && Media.player.canSeek
                value: Media.length > 0 ? Media.position / Media.length : 0
                onMoved: function (v) { Media.seek(v * Media.length); }
            }
            RowLayout {
                Layout.fillWidth: true
                Txt { text: mp.fmt(Media.position); font.pixelSize: mp.m.fsSm; color: Theme.textDim }
                Item { Layout.fillWidth: true }
                Txt { text: Media.length > 0 ? mp.fmt(Media.length) : "En directo"; font.pixelSize: mp.m.fsSm; color: Theme.textDim }
            }
            Row {
                Layout.alignment: Qt.AlignHCenter
                spacing: 14
                IconButton { anchors.verticalCenter: parent.verticalCenter; icon: "prev"; size: 38; enabled: Media.active && Media.player.canGoPrevious; onClicked: Media.prev() }
                IconButton { icon: Media.playing ? "pause" : "play"; size: 48; filled: true; enabled: Media.active && Media.player.canTogglePlaying; onClicked: Media.toggle() }
                IconButton { anchors.verticalCenter: parent.verticalCenter; icon: "next"; size: 38; enabled: Media.active && Media.player.canGoNext; onClicked: Media.next() }
            }
        }
    }
    // espectro
    Item {
        visible: Media.active
        Layout.fillWidth: true
        Layout.preferredHeight: mp.m.compact ? 54 : 72
        Row {
            id: spec
            anchors.fill: parent
            spacing: 3
            Repeater {
                model: Cava.bars
                Rectangle {
                    required property int index
                    width: (spec.width - (Cava.bars - 1) * spec.spacing) / Cava.bars
                    height: Math.max(3, (Cava.levels[index] || 0) * spec.height)
                    anchors.bottom: parent.bottom
                    radius: Math.min(width / 2, 3)
                    gradient: Gradient { GradientStop { position: 0; color: Theme.accent2 } GradientStop { position: 1; color: Theme.accent } }
                    opacity: Media.playing ? 1 : 0.35
                }
            }
        }
        Txt { anchors.centerIn: parent; visible: !Cava.available; text: "Espectro no disponible: falta cava"; font.pixelSize: mp.m.fsSm; color: Theme.textMute }
    }
}
