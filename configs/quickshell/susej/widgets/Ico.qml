import QtQuick
import qs.theme

// Icono de la fuente Symbols Nerd Font.
Text {
    property string name: ""
    text: Theme.icon[name] || ""
    font.family: Theme.iconFont
    color: Theme.text
    verticalAlignment: Text.AlignVCenter
    horizontalAlignment: Text.AlignHCenter
}
