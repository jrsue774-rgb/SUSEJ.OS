// Settings → General → Language & Region. Built on demand via PageLoader in settings.qml.
import QtQuick
import QtQuick.Layouts

ColumnLayout {
    property int tabIdx: 32
    visible: root.tab === 32
    Layout.fillWidth: true
    spacing: 14

    MacHeaderCard {
        icon: "language"
        badgeColor: "#8E8E93"
        title: "Idioma y región"
        description: "Configura el idioma del sistema, la escala de temperatura y el formato regional."
    }

    Section { title: "Idioma del sistema"; icon: "translate" }
    MacList {
        MacInfoRow { label: "Idioma actual (LANG)"; value: root.localeInfo.lang || "es_ES.UTF-8"; mono: true }
        MacDivider {}
        MacInfoRow { label: "Formato de fecha y hora"; value: root.localeInfo.lcTime || "—"; mono: true }
        MacDivider {}
        MacInfoRow { label: "Formato de medidas"; value: root.localeInfo.lcMeasurement || "—"; mono: true }
        MacDivider {}
        ColumnLayout {
            Layout.fillWidth: true; Layout.leftMargin: 14; Layout.rightMargin: 14; Layout.topMargin: 10; Layout.bottomMargin: 10; spacing: 8
            Text { text: "Idiomas instalados"; color: Tok.ink2; font.pixelSize: 12; font.family: Tok.sans }
            Flow {
                Layout.fillWidth: true; spacing: 6
                Repeater {
                    model: root.localeInfo.locales || []
                    delegate: Chip {
                        required property string modelData
                        label: modelData
                        on: root.localeInfo.lang === modelData
                        onPicked: root.setSystemLocale(modelData)
                    }
                }
            }
            Text {
                Layout.fillWidth: true; wrapMode: Text.WordWrap
                text: "El cambio de idioma se aplica a las aplicaciones nuevas y tras el próximo inicio de sesión. Genera otros idiomas en /etc/locale.gen si hace falta."
                color: Tok.ink3; font.pixelSize: 11; font.family: Tok.sans
            }
        }
    }

    Section { title: "Temperatura y unidades"; icon: "thermostat" }
    MacList {
        Item {
            Layout.fillWidth: true; implicitHeight: 46
            RowLayout {
                anchors { fill: parent; leftMargin: 14; rightMargin: 14 }
                spacing: 12
                Text { text: "Temperatura"; color: Tok.ink; font.pixelSize: 13; font.family: Tok.sans; Layout.fillWidth: true; Layout.alignment: Qt.AlignVCenter }
                MacSegmented {
                    Layout.fillWidth: false; Layout.preferredWidth: 240; Layout.alignment: Qt.AlignVCenter
                    value: root.wxUnit
                    model: [
                        { k: "m", l: "Celsius (°C)" },
                        { k: "u", l: "Fahrenheit (°F)" }
                    ]
                    onPicked: (k) => root.saveUnit(k)
                }
            }
        }
    }

    Text {
        visible: root.sysMsg !== ""
        Layout.fillWidth: true; Layout.leftMargin: 4; Layout.rightMargin: 4; wrapMode: Text.WordWrap
        text: root.sysMsg; color: Tok.ink2; font.pixelSize: 11; font.family: Tok.sans
    }
}
