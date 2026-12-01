import QtQuick
import qs.theme

// Barras verticales (historial). Normaliza al máximo visible.
Row {
    id: bg
    property var values: []
    property int capacity: 40
    property color color: Theme.accent
    property color color2: Theme.accent2
    readonly property real peak: Math.max.apply(null, [1].concat(values))
    spacing: Math.max(1, width / capacity * 0.25)

    Repeater {
        model: bg.capacity
        delegate: Rectangle {
            required property int index
            readonly property int vi: index - (bg.capacity - bg.values.length)
            readonly property real v: vi >= 0 ? bg.values[vi] / bg.peak : 0
            anchors.bottom: parent.bottom
            width: (bg.width - bg.spacing * (bg.capacity - 1)) / bg.capacity
            height: Math.max(2, v * bg.height)
            radius: width / 2
            gradient: Gradient {
                GradientStop { position: 0; color: bg.color2 }
                GradientStop { position: 1; color: bg.color }
            }
            opacity: vi >= 0 ? 0.9 : 0.15
            Behavior on height { enabled: Theme.anim; NumberAnimation { duration: 300 } }
        }
    }
}
