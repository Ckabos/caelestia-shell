pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

// Pone el resto del escritorio a juego con el esquema de color.
//
// Con el esquema `dynamic`, Caelestia deriva su paleta del fondo de pantalla,
// pero sólo se repinta a sí mismo: Hyprland seguía con los bordes de un tema
// viejo y la terminal con los colores de pywal. Esto vigila el esquema y
// regenera ambos cuando cambia.
Scope {
    id: root

    // Se espera un poco antes de regenerar: al cambiar de fondo el archivo se
    // reescribe varias veces seguidas y no tiene sentido recargar Hyprland en
    // cada una.
    Timer {
        id: rebote

        interval: 400
        onTriggered: bordes.running = true
    }

    Process {
        id: bordes

        command: [`${Quickshell.env("HOME")}/.local/bin/caelestia-hypr-theme`]
        onExited: terminal.running = true
    }

    // Encadenado y no en paralelo: los dos leen el mismo archivo y lanzarlos a
    // la vez no gana nada.
    Process {
        id: terminal

        command: [`${Quickshell.env("HOME")}/.local/bin/caelestia-term-colours`]
    }

    FileView {
        path: `${Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state"}/caelestia/scheme.json`
        watchChanges: true
        printErrors: false

        onFileChanged: rebote.restart()
    }
}
