import QtQuick
import qs.theme

// Campo de búsqueda SUSEJ. `key(k)` recibe las teclas de navegación (↑ ↓ Enter).
Rectangle {
    id: sf
    property alias text: input.text
    property string placeholder: "Buscar…"
    property int fs: 13
    signal key(int k)
    implicitHeight: fs + 25
    radius: height / 2
    color: Qt.rgba(1, 1, 1, 0.06)
    border.width: input.activeFocus ? 2 : 1
    border.color: input.activeFocus ? Theme.strokeHi : Theme.stroke
    function grab() { input.forceActiveFocus(); }
    Ico { id: ic; anchors { left: parent.left; leftMargin: 14; verticalCenter: parent.verticalCenter } name: "search"; font.pixelSize: sf.fs + 3; color: Theme.accent }
    TextInput {
        id: input
        anchors { left: ic.right; leftMargin: 10; right: parent.right; rightMargin: 14; verticalCenter: parent.verticalCenter }
        color: Theme.text; selectionColor: Theme.accent; clip: true
        font.family: Theme.font; font.weight: Font.Medium; font.pixelSize: sf.fs
        Keys.onPressed: function (e) {
            if ([Qt.Key_Up, Qt.Key_Down, Qt.Key_Return, Qt.Key_Enter].indexOf(e.key) >= 0) { sf.key(e.key); e.accepted = true; }
        }
        Txt { visible: input.text === ""; anchors.verticalCenter: parent.verticalCenter; text: sf.placeholder; font.pixelSize: sf.fs; color: Theme.textMute }
    }
}
