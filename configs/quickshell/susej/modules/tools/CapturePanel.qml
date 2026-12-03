import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.widgets
import qs.modules.shell

// Captura y grabación: región o pantalla completa. Las imágenes van a ~/Pictures/Screenshots
// y los vídeos a ~/Videos.
Modal {
    id: cp
    icon: "camera"; title: "Captura y grabación"
    subtitle: Capture.recording ? "Grabando…" : "Elige qué quieres capturar"
    maxW: 600
    function run(x) { Capture.run(x); }

    GridLayout {
        visible: !Capture.recording
        Layout.fillWidth: true
        columns: cp.width < 480 ? 1 : 2
        columnSpacing: 12; rowSpacing: 12
        Repeater {
            model: [
                { id: "region",     icon: "crop",    label: "Capturar región",   hint: "Super + Shift + S" },
                { id: "full",       icon: "monitor", label: "Capturar pantalla", hint: "Impr" },
                { id: "rec-region", icon: "crop",    label: "Grabar región",     hint: "Arrastra para elegirla", rec: true },
                { id: "rec-full",   icon: "video",   label: "Grabar pantalla",   hint: "Super + Shift + G", rec: true }
            ]
            delegate: Rectangle {
                id: opt
                required property var modelData
                required property int index
                Layout.fillWidth: true
                Layout.preferredHeight: cp.m.compact ? 66 : 76
                radius: cp.m.barRadius
                color: ma.containsMouse ? Theme.glassHi : Qt.rgba(1, 1, 1, 0.05)
                border.width: activeFocus ? 2 : 1
                border.color: activeFocus || ma.containsMouse ? Theme.strokeHi : Theme.stroke
                activeFocusOnTab: true
                Keys.onReturnPressed: cp.run(modelData.id)
                Behavior on color { ColorAnimation { duration: 150 } }
                RowLayout {
                    anchors { fill: parent; leftMargin: 14; rightMargin: 14 }
                    spacing: 12
                    Rectangle {
                        Layout.preferredWidth: 40; Layout.preferredHeight: 40; radius: 12
                        color: opt.modelData.rec ? Theme.dangerSoft : Theme.accentSoft
                        Ico { anchors.centerIn: parent; name: opt.modelData.icon; font.pixelSize: 20; color: opt.modelData.rec ? Theme.danger : Theme.accent }
                    }
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 0
                        Txt { Layout.fillWidth: true; text: opt.modelData.label; font.pixelSize: cp.m.fs; font.weight: Font.DemiBold }
                        Txt { Layout.fillWidth: true; text: opt.modelData.hint; font.pixelSize: cp.m.fsSm; color: Theme.textDim }
                    }
                }
                MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: cp.run(opt.modelData.id) }
            }
        }
    }
    Btn { visible: Capture.recording; Layout.alignment: Qt.AlignHCenter; kind: "danger"; icon: "stop"; text: "Detener grabación"; fs: cp.m.fs; onClicked: Capture.stop() }
    Txt {
        Layout.fillWidth: true; wrapMode: Text.Wrap
        text: "Imágenes en ~/Pictures/Screenshots · vídeos en ~/Videos, con el sonido del sistema si hay salida de audio."
        font.pixelSize: cp.m.fsSm; color: Theme.textMute
    }
}
