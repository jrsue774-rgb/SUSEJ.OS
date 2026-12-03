import QtQuick
import QtQuick.Layouts
import qs.theme
import qs.services
import qs.widgets
import qs.modules.shell

// App de bienvenida: elige programas de los repositorios oficiales y los instala con pacman
// en una terminal a la vista. Se abre sola la primera vez.
Modal {
    id: wl
    icon: "package"; title: "Te damos la bienvenida a SUSEJ"
    subtitle: "Elige los programas que quieras; vienen de los repositorios oficiales de Arch"
    maxW: 820
    property var sel: []
    readonly property bool online: Net.kind !== "none"
    Component.onCompleted: Live.check()
    Component.onDestruction: Settings.setWelcomed()
    function flip(id) { if (Live.installed[id]) return; sel = sel.indexOf(id) >= 0 ? sel.filter(function (x) { return x !== id; }) : sel.concat([id]); }
    function install() { if (sel.length && online) { Live.installApps(sel); closeRequested(); } }
    function toEnd(v) { flick.contentY = Math.max(0, flick.contentHeight - flick.height); }
    function demoState() { return sel.join(" "); }

    Rectangle {
        visible: !wl.online || Live.live
        Layout.fillWidth: true
        Layout.preferredHeight: nt.implicitHeight + 20
        radius: 10
        color: wl.online ? Theme.accentSoft : Theme.dangerSoft
        Txt {
            id: nt
            anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter; margins: 12 }
            wrapMode: Text.Wrap; font.pixelSize: wl.m.fsSm + 1
            text: !wl.online ? "Sin conexión a Internet. Conéctate desde los controles rápidos para poder instalar."
                : "Estás en la sesión live: lo que instales ocupa memoria y se pierde al apagar."
        }
    }
    Repeater {
        model: Live.catalog
        delegate: ColumnLayout {
            id: cat
            required property var modelData
            Layout.fillWidth: true
            spacing: 8
            Row {
                spacing: 8
                Ico { anchors.verticalCenter: parent.verticalCenter; name: cat.modelData.icon; font.pixelSize: wl.m.fs + 3; color: Theme.accent }
                Txt { text: cat.modelData.name; font.pixelSize: wl.m.fs; font.weight: Font.DemiBold }
            }
            GridLayout {
                Layout.fillWidth: true
                columns: wl.width < 560 ? 2 : 3
                columnSpacing: 8; rowSpacing: 8
                Repeater {
                    model: cat.modelData.apps
                    delegate: Rectangle {
                        id: app
                        required property var modelData
                        readonly property bool have: Live.installed[modelData.id] === true
                        readonly property bool on: wl.sel.indexOf(modelData.id) >= 0
                        Layout.fillWidth: true; Layout.preferredWidth: 1; Layout.preferredHeight: 52
                        radius: 10
                        color: on ? Theme.accentSoft : am.containsMouse && !have ? Theme.glassHi : Qt.rgba(1, 1, 1, 0.04)
                        border.width: on || activeFocus ? 2 : 1
                        border.color: on ? Theme.accent : activeFocus ? Theme.strokeHi : Theme.stroke
                        opacity: have ? 0.6 : 1
                        activeFocusOnTab: !have
                        Keys.onSpacePressed: wl.flip(modelData.id)
                        Keys.onReturnPressed: wl.flip(modelData.id)
                        Behavior on color { ColorAnimation { duration: 150 } }
                        RowLayout {
                            anchors { fill: parent; leftMargin: 12; rightMargin: 12 }
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 0
                                Txt { Layout.fillWidth: true; text: app.modelData.name; font.pixelSize: wl.m.fs; font.weight: Font.DemiBold }
                                Txt { Layout.fillWidth: true; text: app.have ? "Ya instalado" : app.modelData.desc; font.pixelSize: wl.m.fsSm; color: Theme.textDim }
                            }
                            Ico { visible: app.on || app.have; name: "check"; font.pixelSize: 17; color: app.have ? Theme.textDim : Theme.accent }
                        }
                        MouseArea { id: am; anchors.fill: parent; hoverEnabled: true; enabled: !app.have; cursorShape: Qt.PointingHandCursor; onClicked: wl.flip(app.modelData.id) }
                    }
                }
            }
        }
    }
    header: Btn { fs: wl.m.fsSm + 1; kind: "primary"; icon: "download"; enabled: wl.sel.length > 0 && wl.online; text: wl.sel.length ? "Instalar " + wl.sel.length : "Instalar"; onClicked: wl.install() }
}
