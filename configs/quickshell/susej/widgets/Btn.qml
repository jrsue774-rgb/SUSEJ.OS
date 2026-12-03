import QtQuick
import qs.theme

// Botón SUSEJ con texto e icono opcional. kind: "normal" | "primary" | "danger".
Rectangle {
    id: b
    property string text: ""
    property string icon: ""
    property string kind: "normal"
    property int fs: 13
    signal clicked()
    implicitWidth: r.implicitWidth + 28; implicitHeight: fs + 22
    width: implicitWidth; height: implicitHeight
    radius: height / 2
    opacity: enabled ? 1 : 0.4
    activeFocusOnTab: true
    readonly property color base: kind === "primary" ? Theme.accent : kind === "danger" ? Theme.danger : Theme.a(Theme.glassHiBase, 0.55)
    color: ma.containsMouse ? Qt.lighter(base, 1.15) : base
    border.width: activeFocus ? 2 : 1
    border.color: activeFocus ? "white" : kind === "normal" ? Theme.stroke : "transparent"
    Behavior on color { ColorAnimation { duration: 150 } }
    Keys.onReturnPressed: clicked()
    Keys.onSpacePressed: clicked()
    Row {
        id: r
        anchors.centerIn: parent
        spacing: 8
        Ico { visible: b.icon !== ""; anchors.verticalCenter: parent.verticalCenter; name: b.icon; font.pixelSize: b.fs + 3; color: b.kind === "normal" ? Theme.text : "white" }
        Txt { anchors.verticalCenter: parent.verticalCenter; text: b.text; font.pixelSize: b.fs; font.weight: Font.DemiBold; color: b.kind === "normal" ? Theme.text : "white" }
    }
    MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: b.clicked() }
}
