pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Rotación automática del fondo de pantalla.
//
// Con el esquema `dynamic`, cambiar de fondo repinta toda la paleta: panel,
// bordes de Hyprland y terminal. Así que esto no cambia sólo la imagen, cambia
// el aspecto del escritorio entero.
//
// El interruptor se guarda en su propio archivo y no en el estado del plugin,
// que es C++ y obligaría a recompilar para añadir un campo.
Singleton {
    id: root

    property bool enabled: false
    property int intervalMinutes: 60

    readonly property string file: `${Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state"}/caelestia/wallpaper-auto.json`

    function toggle(): void {
        root.enabled = !root.enabled;
        root.save();
    }

    function setInterval(mins: int): void {
        root.intervalMinutes = Math.max(1, mins);
        root.save();
    }

    function save(): void {
        view.setText(JSON.stringify({
            enabled: root.enabled,
            intervalMinutes: root.intervalMinutes
        }, null, 2));
    }

    // Cambia ya, sin esperar al siguiente ciclo.
    function now(): void {
        proc.running = true;
    }

    Process {
        id: proc

        command: ["caelestia", "wallpaper", "-r"]
    }

    FileView {
        id: view

        path: root.file
        watchChanges: true
        printErrors: false

        onLoaded: {
            try {
                const d = JSON.parse(text());
                root.enabled = d?.enabled ?? false;
                root.intervalMinutes = d?.intervalMinutes ?? 60;
            } catch (e) {
                // Primer arranque o archivo ilegible: se queda apagado.
            }
        }
    }
}
