import QtQuick
import Quickshell
import qs.theme
import qs.services
import qs.modules.desktop
import qs.modules.tools

// Paneles a pantalla completa: escritorio oscurecido y el panel abierto encima.
// Los usan ScreenShell (Hyprland) y Surface (vista previa). Cerrados, no existen.
Item {
    id: ov
    required property var m

    Rectangle {
        anchors.fill: parent
        color: Qt.rgba(0, 0.005, 0.03, ShellState.wallpaperOpen ? 0.72 : 0.55)
        opacity: 0
        Component.onCompleted: opacity = 1
        Behavior on opacity { NumberAnimation { duration: 180; easing.type: Easing.OutCubic } }
        MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onClicked: ShellState.close() }
    }
    Loader {
        id: ld
        anchors.fill: parent
        focus: true
        sourceComponent: ({ wallpaper: wallpaper, themes: themes, media: media, capture: capture, clipboard: clipboard, windows: windows, weather: weather, welcome: welcome, install: install })[ShellState.panel] || null
        onLoaded: { item.forceActiveFocus(); intro.restart(); }
        NumberAnimation { id: intro; target: ld; property: "opacity"; from: 0; to: 1; duration: 200; easing.type: Easing.OutCubic }
    }
    Connections { target: ld.item; ignoreUnknownSignals: true; function onCloseRequested() { Qt.callLater(ShellState.close); } }

    // vista previa: SUSEJ_DEMO_STEPS="go:3,setFilter:verde,apply" llama a funciones del panel (una cada 700 ms)
    Timer {
        property var steps: Config.isPreview ? (Quickshell.env("SUSEJ_DEMO_STEPS") || "").split(",").filter(function (x) { return x !== ""; }) : []
        running: steps.length > 0 && ld.item !== null
        interval: 700; repeat: true
        onTriggered: {
            var st = steps[0].split(":"), f = st[0], v = st.slice(1).join(":");
            steps = steps.slice(1);
            ld.item[f](v !== "" && !isNaN(v) ? Number(v) : v);
            console.log("SUSEJ paso", f, v, "| panel:", ShellState.panel, "|", ld.item && ld.item.demoState ? ld.item.demoState() : "");
        }
    }

    Component { id: welcome; WelcomePanel { m: ov.m } }
    Component { id: install; InstallPanel { m: ov.m } }
    Component { id: weather; WeatherPanel { m: ov.m } }
    Component { id: windows; WindowsPanel { m: ov.m } }
    Component { id: clipboard; ClipboardPanel { m: ov.m } }
    Component { id: capture; CapturePanel { m: ov.m } }
    Component { id: media; MediaPanel { m: ov.m } }
    Component { id: themes; ThemesPanel { m: ov.m } }
    Component { id: wallpaper; WallpaperPicker { m: ov.m } }
}
