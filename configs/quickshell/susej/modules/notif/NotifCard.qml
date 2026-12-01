import QtQuick
import QtQuick.Layouts
import Quickshell
import qs.theme
import qs.services
import qs.widgets

// Tarjeta de una notificación (aviso emergente o entrada del centro).
// Clic en la tarjeta: primera acción si la hay. X: quitar.  Críticas: borde rojo.
Glass {
    id: card
    required property var m
    required property var entry
    property bool popup: false          // aviso emergente: fondo casi opaco y cierre solo oculta
    readonly property bool critical: entry && entry.urgency === 2
    readonly property int pad: m.c(9, 10, 12)
    readonly property int iconSz: m.c(30, 34, 38)

    implicitHeight: body.implicitHeight + 2 * pad
    radius: m.barRadius
    color: popup ? Qt.rgba(0.03, 0.05, 0.16, 0.94) : (ma.containsMouse ? Theme.glassHi : Theme.glass)
    border.color: critical ? Theme.danger : (popup ? Theme.strokeHi : Theme.stroke)

    // barra de color a la izquierda: rojo crítica, azul normal
    Rectangle {
        anchors { left: parent.left; top: parent.top; bottom: parent.bottom; margins: 6 }
        width: 3; radius: 1.5
        color: card.critical ? Theme.danger : Theme.accent
        opacity: card.entry && card.entry.urgency === 0 ? 0.4 : 1
    }

    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: card.entry && card.entry.actions.length > 0 ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: if (card.entry.actions.length > 0) Notifs.invoke(card.entry.uid, card.entry.actions[0])
    }

    RowLayout {
        id: body
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: card.pad; leftMargin: card.pad + 6 }
        spacing: m.c(8, 10, 12)

        // icono: imagen de la notificación > icono de la app > glifo
        Item {
            Layout.preferredWidth: card.iconSz; Layout.preferredHeight: card.iconSz
            Layout.alignment: Qt.AlignTop
            Rectangle {
                anchors.fill: parent
                radius: width * 0.28
                color: card.critical ? "#3a0d1f" : "#16255e"
                border.width: 1; border.color: Theme.stroke
                visible: img.status !== Image.Ready
                Ico {
                    anchors.centerIn: parent
                    name: card.critical ? "alert" : "bell"
                    font.pixelSize: parent.width * 0.5
                    color: card.critical ? Theme.danger : Theme.text
                }
            }
            Image {
                id: img
                anchors.fill: parent
                source: !card.entry ? ""
                      : card.entry.image !== "" ? card.entry.image
                      : card.entry.appIcon !== "" ? (card.entry.appIcon.indexOf("/") === 0 ? "file://" + card.entry.appIcon : Quickshell.iconPath(card.entry.appIcon, true))
                      : ""
                sourceSize: Qt.size(card.iconSz * 2, card.iconSz * 2)
                fillMode: Image.PreserveAspectFit
                asynchronous: true
                visible: status === Image.Ready
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2
            RowLayout {
                Layout.fillWidth: true
                spacing: 6
                Txt {
                    Layout.fillWidth: true
                    text: card.entry ? card.entry.appName : ""
                    font.pixelSize: m.barFsSm
                    color: Theme.textDim
                }
                Txt {
                    text: card.entry ? (Notifs.now, Notifs.ago(card.entry.time)) : ""
                    font.pixelSize: m.barFsSm
                    color: Theme.textMute
                }
                Rectangle {   // cerrar
                    Layout.preferredWidth: m.c(20, 22, 24); Layout.preferredHeight: Layout.preferredWidth
                    radius: width / 2
                    color: closeMa.containsMouse ? Theme.glassHi : "transparent"
                    Ico { anchors.centerIn: parent; name: "close"; font.pixelSize: m.barIcon - 2; color: Theme.textDim }
                    Clickable {
                        id: closeMa; anchors.fill: parent
                        onClicked: card.popup ? Notifs.hidePopup(card.entry.uid) : Notifs.remove(card.entry.uid)
                    }
                }
            }
            Txt {
                Layout.fillWidth: true
                text: card.entry ? card.entry.summary : ""
                font.pixelSize: m.barFs + 1
                font.weight: Font.DemiBold
                wrapMode: Text.Wrap
                maximumLineCount: 2
            }
            Txt {
                Layout.fillWidth: true
                visible: text !== ""
                text: card.entry ? card.entry.body : ""
                font.pixelSize: m.barFs
                color: Theme.textDim
                wrapMode: Text.Wrap
                maximumLineCount: card.popup ? 3 : 4
                textFormat: Text.PlainText
            }
            // acciones
            Flow {
                Layout.fillWidth: true
                Layout.topMargin: 4
                visible: card.entry && card.entry.actions.length > 0
                spacing: 6
                Repeater {
                    model: card.entry ? card.entry.actions : []
                    delegate: Rectangle {
                        required property var modelData
                        width: at.implicitWidth + 20; height: at.implicitHeight + 10
                        radius: height / 2
                        color: am.containsMouse ? Theme.accent : Theme.glassHi
                        border.width: 1; border.color: Theme.stroke
                        Txt { id: at; anchors.centerIn: parent; text: modelData.text; font.pixelSize: m.barFsSm }
                        Clickable { id: am; anchors.fill: parent; onClicked: Notifs.invoke(card.entry.uid, modelData) }
                    }
                }
            }
        }
    }
}
