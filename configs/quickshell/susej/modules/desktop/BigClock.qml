import QtQuick
import Quickshell
import qs.theme
import qs.services
import qs.widgets

// Reloj grande: hora, día, fecha, lema y clima. Se puede arrastrar o colocar en 9 posiciones
// (Controles rápidos › Apariencia); siempre queda completo en el área libre.
Item {
    id: bc
    required property var m

    SystemClock { id: clk; precision: SystemClock.Minutes }
    // SUSEJ_DEMO_DATE=2026-12-02T10:24 fija la fecha en la vista previa (probar días largos)
    readonly property string demoDate: Config.isPreview ? (Quickshell.env("SUSEJ_DEMO_DATE") || "") : ""
    readonly property date now: demoDate !== "" ? new Date(demoDate) : clk.date
    readonly property var loc: Qt.locale(Settings.clockLocale)
    readonly property bool cjk: Settings.clockLang === "ja" || Settings.clockLang === "zh"
    readonly property bool bold: shown === "negrita"
    readonly property bool geo: shown === "geometrico"
    readonly property color geoTone: Settings.clockAccent ? Theme.accent : Theme.text      // su único color
    readonly property string hm: Config.use24h ? Qt.formatTime(bc.now, "HH:mm") : Qt.formatTime(bc.now, "h:mm AP").split(" ")[0]
    readonly property int sz: m.clockSize

    readonly property string ap: Config.use24h ? "" : Qt.formatTime(bc.now, "AP")
    readonly property string dayText: { var d = bc.now.toLocaleDateString(loc, "dddd"); return cjk ? d : d.toUpperCase(); }
    readonly property string dateText: cjk ? Qt.formatDate(bc.now, "yyyy年M月d日") : bc.now.toLocaleDateString(loc, "dd MMMM yyyy")

    // cambio de estilo: se desvanece, cambia y vuelve (solo entonces hay animación)
    property string shown: Settings.clockStyle
    Connections { target: Settings; function onClockStyleChanged() { swap.restart(); } }
    Component.onCompleted: shown = Settings.clockStyle      // rompe el enlace: desde aquí lo cambia `swap`
    SequentialAnimation {
        id: swap
        NumberAnimation { target: body; property: "opacity"; to: 0; duration: 150; easing.type: Easing.InCubic }
        ScriptAction { script: bc.shown = Settings.clockStyle }
        NumberAnimation { target: body; property: "opacity"; to: 1; duration: 220; easing.type: Easing.OutCubic }
    }

    // ------------------------------------------------ tamaño y posición
    // Este elemento cubre la pantalla; `free*` es lo que ocupan barra, docks, monitor y panel
    // abierto. El centro se guarda como fracción de la pantalla y se ajusta para que el reloj
    // quede siempre completo dentro del área libre.
    property real freeL: 0
    property real freeT: 0
    property real freeR: 0
    property real freeB: 0
    property real maxH: height
    property bool ready: false
    Timer { interval: 600; running: true; onTriggered: bc.ready = true }     // sin animar al arrancar

    property real fit: Math.min(1, (width - freeL - freeR) / Math.max(1, col.implicitWidth), Math.min(maxH, height - freeT - freeB) / Math.max(1, col.implicitHeight))
    Behavior on fit { enabled: bc.ready; NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
    function clampX(x) { var h = col.implicitWidth * fit / 2; return Math.max(freeL + h, Math.min(width - freeR - h, x)); }
    function clampY(y) { var h = col.implicitHeight * fit / 2; return Math.max(freeT + h, Math.min(height - freeB - h, y)); }

    property bool dragging: false
    property bool glide: true
    property real dragX: 0
    property real dragY: 0
    property real cx: dragging ? dragX : clampX(Settings.clockPos.x * width)
    property real cy: dragging ? dragY : clampY(Settings.clockPos.y * height)
    Behavior on cx { enabled: bc.ready && bc.glide; NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
    Behavior on cy { enabled: bc.ready && bc.glide; NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }

    // pulsar y mover = arrastrar; pulsar sin mover (menos de 7 px) = abrir el calendario
    property point _press
    property point _off
    function dragBegin(px, py) { _press = Qt.point(px, py); _off = Qt.point(cx - px, cy - py); }
    function dragMove(px, py) {
        if (!dragging) {
            if (Math.hypot(px - _press.x, py - _press.y) < 7) return;
            glide = false; dragX = cx; dragY = cy; dragging = true;
        }
        dragX = Math.max(0, Math.min(width, px + _off.x));
        dragY = Math.max(0, Math.min(height, py + _off.y));
    }
    function dragEnd(canceled) {
        if (!dragging) { if (!canceled) ShellState.toggle("calendar"); return; }
        Settings.setClockPos(clampX(dragX) / width, clampY(dragY) / height);
        glide = true; dragging = false;                     // se desliza hasta el sitio ajustado
    }

    MouseArea {
        id: grip
        width: col.width * bc.fit; height: col.height * bc.fit
        x: bc.cx - width / 2; y: bc.cy - height / 2
        preventStealing: true
        cursorShape: bc.dragging ? Qt.ClosedHandCursor : Qt.PointingHandCursor
        onPressed: function (e) { var p = mapToItem(bc, e.x, e.y); bc.dragBegin(p.x, p.y); }
        onPositionChanged: function (e) { if (pressed) { var p = mapToItem(bc, e.x, e.y); bc.dragMove(p.x, p.y); } }
        onReleased: bc.dragEnd(false)
        onCanceled: bc.dragEnd(true)
    }
    Rectangle {   // marco mientras se arrastra
        anchors { fill: grip; margins: -10 }
        radius: m.radius
        color: Theme.accentFaint
        border.width: 1; border.color: Theme.strokeHi
        opacity: bc.dragging ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 150 } }
    }
    // vista previa: SUSEJ_DEMO_DRAG="x,y" pulsa el reloj, lo arrastra a ese punto y lo suelta
    // ("click" = pulsar sin mover); SUSEJ_DEMO_HOLD=1 lo deja sin soltar
    Timer {
        readonly property string spec: Config.isPreview ? (Quickshell.env("SUSEJ_DEMO_DRAG") || "") : ""
        running: spec !== ""; interval: 1500
        onTriggered: {
            var x = bc.cx, y = bc.cy, t = spec.split(",").map(Number);
            bc.dragBegin(x, y);
            if (spec === "click") bc.dragMove(x + 3, y + 2);
            else for (var i = 1; i <= 10; i++) bc.dragMove(x + (t[0] - x) * i / 10, y + (t[1] - y) * i / 10);
            if (Quickshell.env("SUSEJ_DEMO_HOLD") !== "1") bc.dragEnd(false);
        }
    }
    Timer {   // informe de la prueba: límites reales del reloj frente al área libre
        running: Config.isPreview && Quickshell.env("SUSEJ_DEMO_POSLOG") === "1"; interval: 2800
        onTriggered: {
            var l = bc.cx - col.width * bc.fit / 2, r = bc.cx + col.width * bc.fit / 2, t = bc.cy - col.height * bc.fit / 2, b = bc.cy + col.height * bc.fit / 2;
            var ok = l >= bc.freeL - 0.6 && r <= bc.width - bc.freeR + 0.6 && t >= bc.freeT - 0.6 && b <= bc.height - bc.freeB + 0.6;
            console.log("SUSEJ reloj", bc.width + "x" + bc.height, "pos", JSON.stringify(Settings.clockPos), "caja", [l, t, r, b].map(Math.round).join(","),
                        "libre", [bc.freeL, bc.freeT, bc.width - bc.freeR, bc.height - bc.freeB].map(Math.round).join(","), "escala", bc.fit.toFixed(2), ok ? "DENTRO" : "FUERA", "panel:", ShellState.panel);
        }
    }

    Column {
        id: col
        x: Math.round(bc.cx - width / 2); y: Math.round(bc.cy - height / 2)      // píxeles enteros: texto nítido
        scale: bc.fit
        spacing: Math.round(bc.sz * 0.06)

        // cuerpo del reloj según el estilo (Controles rápidos › Apariencia)
        Loader {
            id: body
            anchors.horizontalCenter: parent.horizontalCenter
            sourceComponent: bc.geo ? geometrico : classic
        }
        Txt {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: !bc.geo          // «Geométrico»: solo día, fecha y hora
            text: Config.motto
            font.pixelSize: Math.round(bc.sz * 0.11)
            color: Theme.textDim
        }
        // clima (clic → panel)
        Glass {
            anchors.horizontalCenter: parent.horizontalCenter
            width: wr.implicitWidth + bc.sz * 0.22; height: wr.implicitHeight + bc.sz * 0.1
            radius: height / 2
            hovered: wMa.containsMouse
            Row {
                id: wr
                anchors.centerIn: parent
                spacing: Math.round(bc.sz * 0.06)
                Ico { anchors.verticalCenter: parent.verticalCenter; name: Weather.now ? Weather.icon(Weather.now.code, Weather.now.day) : Weather.offline ? "netOff" : "partly"; font.pixelSize: Math.max(13, Math.round(bc.sz * 0.14)); color: bc.geo ? bc.geoTone : Theme.accent }
                Txt {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Settings.place.name + "  ·  " + (Weather.now ? Math.round(Weather.now.temp) + " °C" : Weather.offline ? (Weather.httpError ? "No disponible" : "Sin conexión") : "…")
                    font.pixelSize: Math.max(11, Math.round(bc.sz * 0.1))
                }
            }
            MouseArea { id: wMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: ShellState.toggle("weather") }
        }
    }

    Component {
        id: geometrico
        ClockGeometrico {
            sz: bc.sz; cjk: bc.cjk; day: bc.dayText; tone: bc.geoTone
            time: bc.hm + (bc.ap ? " " + bc.ap : "")
            date: bc.cjk ? bc.dateText : bc.now.toLocaleDateString(bc.loc, "dd MMM yyyy").replace(".", "").toUpperCase()
        }
    }
    Component {
        id: classic
        Column {
        spacing: Math.round(bc.sz * 0.06)
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: Math.round(bc.sz * 0.06)
            // estilo «fino»: dígitos finos · «negrita»: horas gruesas y minutos en el color de acento
            Text {
                id: time
                textFormat: Text.StyledText
                text: bc.bold
                    ? bc.hm.split(":")[0] + "<font color='" + Theme.accent + "'>:" + bc.hm.split(":")[1] + "</font>"
                    : bc.hm
                font.family: bc.bold ? Theme.font : Theme.fontThin
                font.weight: bc.bold ? Font.Black : Font.Thin
                font.pixelSize: bc.bold ? Math.round(bc.sz * 0.9) : bc.sz
                font.features: ({ "tnum": 1 })
                color: Theme.text
                style: bc.bold ? Text.Normal : Text.Raised
                styleColor: Theme.accentSoft
            }
            Text {
                visible: !Config.use24h
                anchors.baseline: time.baseline
                text: Qt.formatTime(bc.now, "AP")
                font.family: Theme.font
                font.pixelSize: Math.round(bc.sz * 0.2)
                color: Theme.accent
            }
        }
        Txt {
            anchors.horizontalCenter: parent.horizontalCenter
            text: bc.cjk ? bc.now.toLocaleDateString(bc.loc, "dddd") : bc.now.toLocaleDateString(bc.loc, "dddd").toUpperCase()
            font.pixelSize: Math.round(bc.sz * 0.2)
            font.letterSpacing: bc.cjk ? Math.round(bc.sz * 0.04) : Math.round(bc.sz * 0.13)
            font.weight: bc.bold ? Font.DemiBold : Font.Light
        }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: Math.round(bc.sz * 0.08)
            Rectangle { anchors.verticalCenter: parent.verticalCenter; width: bc.sz * 0.4; height: 1; color: Theme.textDim; opacity: 0.6 }
            Glass {
                width: dateTxt.implicitWidth + bc.sz * 0.2
                height: dateTxt.implicitHeight + bc.sz * 0.06
                radius: height / 2
                Txt {
                    id: dateTxt
                    anchors.centerIn: parent
                    text: bc.cjk ? Qt.formatDate(bc.now, "yyyy年M月d日")
                                 : bc.now.toLocaleDateString(bc.loc, "dd MMMM yyyy").toUpperCase()
                    font.pixelSize: Math.round(bc.sz * 0.12)
                    font.letterSpacing: 2
                }
            }
            Rectangle { anchors.verticalCenter: parent.verticalCenter; width: bc.sz * 0.4; height: 1; color: Theme.textDim; opacity: 0.6 }
        }
        }
    }
}
