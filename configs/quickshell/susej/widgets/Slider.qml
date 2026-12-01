import QtQuick
import qs.theme

// Deslizador SUSEJ (0..1). `moved(v)` mientras se arrastra (como mucho cada 100 ms)
// y al soltar; la rueda del ratón sube/baja un 5 %.
Item {
    id: sl
    property real value: 0
    property bool enabled: true
    property color fill: Theme.accent
    signal moved(real v)

    implicitHeight: 22
    readonly property real shown: ma.pressed ? _drag : Math.max(0, Math.min(1, value))
    property real _drag: 0
    property real _pending: -1

    Rectangle {   // pista
        anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter }
        height: 6; radius: 3
        color: Qt.rgba(1, 1, 1, 0.10)
        Rectangle {   // relleno
            width: parent.width * sl.shown; height: parent.height; radius: 3
            color: sl.enabled ? sl.fill : Theme.textMute
        }
    }
    Rectangle {   // tirador
        x: (sl.width - width) * sl.shown
        anchors.verticalCenter: parent.verticalCenter
        width: 16; height: 16; radius: 8
        color: "white"
        visible: sl.enabled
        border.width: ma.containsMouse || ma.pressed ? 3 : 0
        border.color: Qt.rgba(0.18, 0.48, 1, 0.5)
    }
    Timer {
        id: throttle; interval: 100
        onTriggered: if (sl._pending >= 0) { sl.moved(sl._pending); sl._pending = -1; }
    }
    MouseArea {
        id: ma
        anchors.fill: parent
        enabled: sl.enabled
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        function at(x) { return Math.max(0, Math.min(1, x / width)); }
        onPressed: function (e) { sl._drag = at(e.x); sl._pending = sl._drag; throttle.start(); }
        onPositionChanged: function (e) { if (pressed) { sl._drag = at(e.x); sl._pending = sl._drag; if (!throttle.running) throttle.start(); } }
        onReleased: { throttle.stop(); sl._pending = -1; sl.moved(sl._drag); }
        onWheel: function (w) { sl.moved(Math.max(0, Math.min(1, sl.value + (w.angleDelta.y > 0 ? 0.05 : -0.05)))); }
    }
}
