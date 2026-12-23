pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

// Mantiene los bordes de Hyprland a juego con el esquema de color.
//
// Con el esquema `dynamic`, Caelestia deriva su paleta del fondo de pantalla,
// pero Hyprland no se entera y sus bordes se quedaban con los de un tema
// viejo. Esto vigila el esquema y regenera conf/theme.lua cuando cambia.
Scope {
    id: root

    // Se espera un poco antes de regenerar: al cambiar de fondo el archivo se
    // reescribe varias veces seguidas y no tiene sentido recargar Hyprland en
    // cada una.
    Timer {
        id: rebote

        interval: 400
        onTriggered: proc.running = true
    }

    Process {
        id: proc

        command: [`${Quickshell.env("HOME")}/.local/bin/caelestia-hypr-theme`]
    }

    FileView {
        path: `${Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state"}/caelestia/scheme.json`
        watchChanges: true
        printErrors: false

        onFileChanged: rebote.restart()
    }
}
