import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.widgets
import qs.modules.shell

// «Instalar SUSEJ»: aviso y acceso a archinstall, solo en la sesión live.
Modal {
    id: ip
    icon: "disk"; title: "Instalar SUSEJ"; subtitle: "Con archinstall, el instalador oficial de Arch Linux"
    maxW: 560
    property bool ok: false
    function accept(v) { ok = true; }
    function start() { if (ok && Live.live) { Live.installSystem(); closeRequested(); } }

    Empty { visible: !Live.live; icon: "disk"; fs: ip.m.fs; title: "Solo en la sesión live"; text: "SUSEJ ya se está ejecutando desde un disco, así que no hay nada que instalar." }
    Rectangle {
        visible: Live.live
        Layout.fillWidth: true
        Layout.preferredHeight: wc.implicitHeight + 28
        radius: ip.m.barRadius
        color: Theme.dangerSoft
        border.width: 1; border.color: Theme.danger
        RowLayout {
            id: wc
            anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; margins: 14 }
            spacing: 14
            Ico { name: "alert"; font.pixelSize: 30; color: Theme.danger }
            Txt {
                Layout.fillWidth: true; wrapMode: Text.Wrap; font.pixelSize: ip.m.fs
                text: "El instalador puede borrar todo el disco que elijas: sistemas, programas y archivos. Haz antes una copia de lo importante y comprueba bien qué disco seleccionas."
            }
        }
    }
    Txt {
        visible: Live.live
        Layout.fillWidth: true; wrapMode: Text.Wrap; font.pixelSize: ip.m.fs; color: Theme.textDim
        text: "Necesita Internet. Por ahora instala Arch Linux con el perfil que elijas; el escritorio SUSEJ todavía no se copia al disco automáticamente."
    }
    RowLayout {
        visible: Live.live
        Layout.fillWidth: true
        spacing: 12
        Toggle { checked: ip.ok; onColor: Theme.danger; onToggled: ip.ok = !ip.ok }
        Txt {
            Layout.fillWidth: true; wrapMode: Text.Wrap; text: "Entiendo que puede borrar el disco"; font.pixelSize: ip.m.fs
            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: ip.ok = !ip.ok }
        }
    }
    Row {
        visible: Live.live
        Layout.alignment: Qt.AlignRight
        spacing: 10
        Btn { text: "Cancelar"; fs: ip.m.fs; onClicked: ip.closeRequested() }
        Btn { text: "Abrir instalador"; kind: "danger"; fs: ip.m.fs; enabled: ip.ok; onClicked: ip.start() }
    }
}
