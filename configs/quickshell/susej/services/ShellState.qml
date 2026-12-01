pragma Singleton

import QtQuick
import Quickshell

// SUSEJ — estado compartido de la interfaz (paneles abiertos).
Singleton {
    property bool sysmonOpen: false     // monitor desplegable (pantallas compactas)
}
