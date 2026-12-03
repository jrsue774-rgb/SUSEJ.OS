import QtQuick
import qs.theme
import qs.services
import qs.widgets

// Carrusel de fondos SUSEJ a pantalla completa: franja de paralelogramos inclinados, el
// seleccionado más grande en el centro. Rueda o ←/→ deslizan; clic en un panel lo centra;
// Enter o clic en el central aplica y cierra; Esc o clic fuera cierra.
// Solo existen los huecos visibles: al deslizar se reciclan y cargan otra miniatura.
Item {
    id: wp
    required property var m
    signal closeRequested()

    // ------------------------------------------------ lista y filtro por color
    property string filter: ""
    readonly property var items: filter === "" ? Wallpapers.list
        : Wallpapers.list.filter(function (p) { return WallColors.groups[p] === wp.filter; })
    readonly property int count: items.length
    property int target: 0                 // índice virtual (la franja es circular)
    property real pos: target
    property bool animate: false
    Behavior on pos { enabled: wp.animate; NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
    function mod(a, n) { return ((a % n) + n) % n; }
    readonly property string selPath: count > 0 ? items[mod(target, count)] : ""

    function center() { animate = false; target = Math.max(0, items.indexOf(Wallpapers.current)); Qt.callLater(function () { wp.animate = true; }); }
    function demoState() { return count + " fondos, central: " + selPath.split("/").pop(); }
    function setFilter(f) { filter = f; }
    function go(d) { if (count > 1) target += d; }
    function apply() { if (selPath !== "") { Wallpapers.set(selPath); closeRequested(); } }
    onItemsChanged: center()
    Component.onCompleted: { Wallpapers.refresh(); WallColors.step(); center(); }

    focus: true
    Keys.onLeftPressed: go(-1)
    Keys.onRightPressed: go(1)
    Keys.onReturnPressed: apply()
    Keys.onEnterPressed: apply()
    Keys.onEscapePressed: closeRequested()

    // ------------------------------------------------ geometría
    readonly property int shown: m.compact ? 5 : m.medium ? 7 : 9
    readonly property real tan: 0.2309                                  // 13°
    readonly property real gapW: 5
    readonly property real bigH: Math.round(height * (m.compact ? 0.40 : 0.46))
    readonly property real bigW: Math.round(Math.min(width * (m.compact ? 0.42 : 0.32), bigH * 1.35))
    readonly property real smallH: Math.round(bigH * 0.80)
    // los extremos quedan cortados por el borde de la pantalla
    readonly property real smallW: (width - bigW - (shown - 1) * gapW) / (shown - 1.9)
    function offset(d) {
        var a = Math.abs(d), first = (bigW + smallW) / 2 + gapW;
        return (d < 0 ? -1 : 1) * (a <= 1 ? a * first : first + (a - 1) * (smallW + gapW));
    }

    MouseArea { anchors.fill: parent; onClicked: wp.closeRequested() }
    WheelHandler {
        property real acc: 0               // touchpad: acumula hasta un paso
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: function (e) {
            acc += e.angleDelta.y !== 0 ? e.angleDelta.y : e.angleDelta.x;
            while (Math.abs(acc) >= 120) { wp.go(acc > 0 ? -1 : 1); acc += acc > 0 ? -120 : 120; }
        }
    }

    // ------------------------------------------------ franja
    Item {
        id: strip
        anchors { left: parent.left; right: parent.right; verticalCenter: parent.verticalCenter }
        height: wp.bigH + 24

        Repeater {
            model: wp.count > 0 ? wp.shown + 2 : 0
            delegate: Item {
                id: slot
                required property int index
                readonly property int n: wp.shown + 2
                // índice virtual de este hueco: el congruente con `index` más cercano al centro
                readonly property int v: index + n * Math.round((wp.pos - index) / n)
                readonly property real d: v - wp.pos
                readonly property real near: Math.max(0, 1 - Math.abs(d))          // 1 = central
                readonly property string path: wp.count > 0 ? wp.items[wp.mod(v, wp.count)] : ""
                visible: wp.count > 1 || v === wp.target
                width: wp.smallW + (wp.bigW - wp.smallW) * near
                height: wp.smallH + (wp.bigH - wp.smallH) * near
                x: strip.width / 2 + wp.offset(d) - width / 2
                y: (strip.height - height) / 2 - 8 * near                          // central, ligeramente elevado
                z: near
                transform: Matrix4x4 {
                    matrix: Qt.matrix4x4(1, -wp.tan, 0, wp.tan * slot.height / 2, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1)
                }

                Rectangle {   // sombra suave del central
                    anchors { fill: parent; margins: -7; topMargin: 4; bottomMargin: -14 }
                    radius: 10; color: "black"; opacity: 0.35 * slot.near
                }
                Item {
                    id: frame
                    anchors.fill: parent
                    clip: true
                    Rectangle { anchors.fill: parent; color: Theme.glassBase }
                    Ico {
                        anchors.centerIn: parent
                        visible: img.status !== Image.Ready
                        name: img.status === Image.Error ? "alert" : "image"
                        font.pixelSize: 26; color: Theme.textMute
                    }
                    Image {   // se desinclina: la foto queda recta y solo el recorte es oblicuo
                        id: img
                        width: frame.width + wp.tan * frame.height; height: frame.height
                        x: -wp.tan * frame.height / 2
                        source: slot.path !== "" ? Wallpapers.url(slot.path) : ""
                        sourceSize.height: Math.ceil(wp.bigH)
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        opacity: status === Image.Ready ? 1 : 0
                        Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
                        transform: Matrix4x4 {
                            matrix: Qt.matrix4x4(1, wp.tan, 0, -wp.tan * frame.height / 2, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1)
                        }
                    }
                    Rectangle {   // los laterales, atenuados
                        anchors.fill: parent; color: "black"
                        opacity: (1 - slot.near) * (ma.containsMouse ? 0.12 : 0.38)
                        Behavior on opacity { NumberAnimation { duration: 150 } }
                    }
                }
                Rectangle {   // borde fino claro; tapa además el dentado del recorte
                    anchors.fill: parent
                    color: "transparent"; antialiasing: true
                    border.width: slot.near > 0.5 ? 2 : 1
                    border.color: Qt.rgba(1, 1, 1, 0.14 + 0.76 * slot.near)
                }
                Rectangle {   // fondo en uso
                    visible: slot.path === Wallpapers.current
                    anchors { right: parent.right; top: parent.top; margins: 10 }
                    width: 24; height: 24; radius: 12; color: Theme.accent
                    Ico { anchors.centerIn: parent; name: "check"; font.pixelSize: 14; color: "white" }
                }
                MouseArea {
                    id: ma
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: if (slot.v === wp.target) wp.apply(); else wp.target = slot.v
                }
            }
        }
    }

    // ------------------------------------------------ filtro por color dominante
    Glass {
        anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: m.barH + 2 * m.margin + m.gap }
        width: dots.implicitWidth + 24; height: 40; radius: 20
        color: Theme.panel
        Row {
            id: dots
            anchors.centerIn: parent
            spacing: m.compact ? 8 : 10
            Repeater {
                model: [{ id: "", label: "Todos", color: "transparent" }].concat(WallColors.defs)
                delegate: Item {
                    id: dot
                    required property var modelData
                    readonly property bool sel: wp.filter === modelData.id
                    readonly property bool has: modelData.id === "" || Wallpapers.list.some(function (p) { return WallColors.groups[p] === dot.modelData.id; })
                    width: modelData.id === "" ? all.implicitWidth + 18 : 24; height: 24
                    opacity: has ? 1 : 0.28
                    Rectangle {
                        anchors.centerIn: parent
                        width: dot.modelData.id === "" ? parent.width : (dot.sel || dotMa.containsMouse ? 22 : 18)
                        height: dot.modelData.id === "" ? 24 : width
                        radius: height / 2
                        color: dot.modelData.id === "" ? (dot.sel ? Theme.accent : dotMa.containsMouse ? Theme.glassHi : "transparent") : dot.modelData.color
                        border.width: dot.sel ? 2 : 1
                        border.color: dot.sel ? "white" : Theme.stroke
                        Behavior on width { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
                    }
                    Txt { id: all; visible: dot.modelData.id === ""; anchors.centerIn: parent; text: "Todos"; font.pixelSize: m.barFsSm; color: dot.sel ? "white" : Theme.textDim }
                    MouseArea {
                        id: dotMa
                        anchors.fill: parent
                        enabled: dot.has
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: wp.setFilter(dot.sel ? "" : dot.modelData.id)
                    }
                }
            }
        }
    }

    // ------------------------------------------------ nombre y ayuda
    Column {
        anchors { horizontalCenter: parent.horizontalCenter; top: strip.bottom; topMargin: m.compact ? 10 : 20 }
        width: parent.width - 40
        spacing: 4
        Txt {
            width: parent.width; horizontalAlignment: Text.AlignHCenter
            text: wp.count === 0 ? "No se encontraron fondos"
                : wp.selPath.split("/").pop().replace(/\.[^.]+$/, "") + (wp.selPath === Wallpapers.current ? "  ·  en uso" : "")
            font.pixelSize: m.fsLg; font.weight: Font.DemiBold
        }
        Txt {
            width: parent.width; horizontalAlignment: Text.AlignHCenter
            text: wp.count === 0 && wp.filter !== "" ? "Ningún fondo de este color; elige otro punto o «Todos»" : wp.count === 0 ? "Copia imágenes png, jpg o webp en ~/Pictures/Wallpapers" : "← → o rueda para moverte  ·  Enter para aplicar  ·  Esc para cerrar"
            font.pixelSize: m.fsSm; color: Theme.textDim
        }
    }
}
