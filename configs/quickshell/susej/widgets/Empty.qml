import QtQuick
import QtQuick.Layouts
import qs.theme

// Estado vacío o de error: icono, título y explicación.
ColumnLayout {
    id: e
    property string icon: "info"
    property string title: ""
    property string text: ""
    property int fs: 13
    Layout.fillWidth: true
    Layout.topMargin: 14; Layout.bottomMargin: 14
    spacing: 6
    Ico { Layout.alignment: Qt.AlignHCenter; name: e.icon; font.pixelSize: 34; color: Theme.textMute }
    Txt { Layout.fillWidth: true; horizontalAlignment: Text.AlignHCenter; text: e.title; font.pixelSize: e.fs + 2; font.weight: Font.DemiBold; wrapMode: Text.Wrap }
    Txt { Layout.fillWidth: true; visible: text !== ""; horizontalAlignment: Text.AlignHCenter; text: e.text; font.pixelSize: e.fs; color: Theme.textDim; wrapMode: Text.Wrap }
}
