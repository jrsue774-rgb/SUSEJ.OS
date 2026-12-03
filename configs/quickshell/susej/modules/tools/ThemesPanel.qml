import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.widgets
import qs.modules.shell

// Selector de temas: 4 temas de SUSEJ con su fondo y, aparte, los colores del fondo (Matugen).
Modal {
    id: tp
    icon: "palette"; title: "Temas"; subtitle: "Colores y fondo de SUSEJ"
    maxW: 700
    function choose(id) { Wallpapers.applyTheme(id); }
    function demoState() { return "tema " + Settings.theme + ", dinámico " + Settings.dynamicColors + ", acento " + Theme.accent; }

    GridLayout {
        Layout.fillWidth: true
        columns: tp.width < 560 ? 1 : 2
        columnSpacing: 12; rowSpacing: 12
        Repeater {
            model: Themes.list
            delegate: Rectangle {
                id: card
                required property var modelData
                readonly property bool sel: !Settings.dynamicColors && Settings.theme === modelData.id
                Layout.fillWidth: true
                Layout.preferredHeight: tp.m.compact ? 104 : 128
                radius: tp.m.barRadius
                color: modelData.colors.glass
                border.width: sel || activeFocus ? 2 : 1
                border.color: sel ? modelData.colors.accent : ma.containsMouse || activeFocus ? Theme.strokeHi : Theme.stroke
                activeFocusOnTab: true
                Keys.onReturnPressed: tp.choose(modelData.id)
                Behavior on border.color { ColorAnimation { duration: 150 } }
                Image {
                    anchors { fill: parent; margins: 2 }
                    source: Wallpapers.url(Wallpapers.bundled + "/" + card.modelData.wall)
                    sourceSize.width: 420; fillMode: Image.PreserveAspectCrop; asynchronous: true
                    opacity: ma.containsMouse ? 0.95 : 0.75
                    Behavior on opacity { NumberAnimation { duration: 180 } }
                }
                Rectangle {
                    anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 2 }
                    height: 52
                    color: Theme.a(card.modelData.colors.glass, 0.9)
                    Column {
                        anchors { left: parent.left; leftMargin: 12; verticalCenter: parent.verticalCenter }
                        Txt { text: card.modelData.name; font.pixelSize: tp.m.fs; font.weight: Font.DemiBold; color: card.modelData.colors.text }
                        Txt { text: card.modelData.desc; font.pixelSize: tp.m.fsSm; color: card.modelData.colors.textDim }
                    }
                    Row {
                        anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
                        spacing: 5
                        Repeater {
                            model: ["accent", "accent2", "stroke"]
                            Rectangle { required property string modelData; width: 14; height: 14; radius: 7; color: card.modelData.colors[modelData] }
                        }
                    }
                }
                Rectangle {
                    visible: card.sel
                    anchors { right: parent.right; top: parent.top; margins: 10 }
                    width: 24; height: 24; radius: 12; color: card.modelData.colors.accent
                    Ico { anchors.centerIn: parent; name: "check"; font.pixelSize: 14; color: "white" }
                }
                MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: tp.choose(card.modelData.id) }
            }
        }
    }
    RowLayout {
        Layout.fillWidth: true
        spacing: 12
        ColumnLayout {
            Layout.fillWidth: true
            spacing: 0
            Txt { Layout.fillWidth: true; text: "Colores del fondo (Matugen)"; font.pixelSize: tp.m.fs; font.weight: Font.DemiBold }
            Txt {
                Layout.fillWidth: true; wrapMode: Text.Wrap
                text: Matugen.available ? "La paleta sale de la imagen; elegir un tema lo apaga" : "No disponible: falta matugen"
                font.pixelSize: tp.m.fsSm; color: Theme.textDim
            }
        }
        Toggle { enabled: Matugen.available; checked: Settings.dynamicColors; onToggled: Settings.setDynamic(!Settings.dynamicColors) }
    }
}
