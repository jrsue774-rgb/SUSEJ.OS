import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.widgets

// Accesos a las herramientas de SUSEJ dentro de los controles rápidos.
GridLayout {
    id: tg
    required property var m
    readonly property var tiles: [
        { id: "themes", icon: "palette", label: "Temas" },
        { id: "media", icon: "music", label: "Multimedia" },
        { id: "capture", icon: "camera", label: "Captura" },
        { id: "clipboard", icon: "clipboard", label: "Portapapeles" },
        { id: "windows", icon: "grid", label: "Ventanas" },
        { id: "weather", icon: "partly", label: "Clima" },
        { id: "welcome", icon: "package", label: "Programas" },
        { id: "lock", icon: "lock", label: "Bloquear" }
    ].concat(Live.live ? [{ id: "install", icon: "disk", label: "Instalar" }] : [])
    columns: 4
    columnSpacing: 8; rowSpacing: 8
    function run(id) {
        if (id === "lock") { ShellState.close(); Power.run("lock"); }
        else ShellState.toggle(id);
    }
    Repeater {
        model: tg.tiles
        delegate: Rectangle {
            id: t
            required property var modelData
            readonly property bool on: modelData.on === true
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            Layout.preferredHeight: tg.m.c(64, 62, 64) + (tg.m.compact ? 12 : 0)
            radius: tg.m.barRadius
            color: on ? Theme.accent : ma.containsMouse ? Theme.glassHi : Qt.rgba(1, 1, 1, 0.05)
            border.width: activeFocus ? 2 : 1
            border.color: activeFocus ? Theme.strokeHi : Theme.stroke
            activeFocusOnTab: true
            Keys.onReturnPressed: tg.run(modelData.id)
            Behavior on color { ColorAnimation { duration: 150 } }
            Column {
                anchors.centerIn: parent
                width: parent.width - 6
                spacing: 4
                Ico { anchors.horizontalCenter: parent.horizontalCenter; name: t.modelData.icon; font.pixelSize: 20; color: t.on ? "white" : Theme.text }
                Txt { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: t.modelData.label; font.pixelSize: tg.m.barFsSm; color: t.on ? "white" : Theme.textDim }
            }
            MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: tg.run(t.modelData.id) }
        }
    }
}
