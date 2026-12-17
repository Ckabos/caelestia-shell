pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Catálogo de atajos para la hoja de ayuda.
//
// Los datos salen de ~/.local/bin/caelestia-keybinds, que lee keybinds.lua.
// No se usa `hyprctl binds` aunque los exponga: ahí sólo está el despachador y
// sus argumentos, y quien abre una ayuda quiere la descripción, que vive en
// los comentarios del archivo.
Singleton {
    id: root

    property var categories: []
    property bool loading: false
    property string error: ""

    readonly property int count: {
        let n = 0;
        for (const c of root.categories)
            n += c.atajos?.length ?? 0;
        return n;
    }

    function reload(): void {
        if (proc.running)
            return;
        root.loading = true;
        proc.running = true;
    }

    Process {
        id: proc

        command: [`${Quickshell.env("HOME")}/.local/bin/caelestia-keybinds`]

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const parsed = JSON.parse(text);
                    root.categories = parsed?.categorias ?? [];
                    root.error = parsed?.error ?? "";
                } catch (e) {
                    root.categories = [];
                    root.error = "no se pudo leer el catálogo";
                }
                root.loading = false;
            }
        }

        onExited: code => {
            if (code !== 0 && root.error.length === 0) {
                root.categories = [];
                root.error = `el generador terminó con código ${code}`;
                root.loading = false;
            }
        }
    }
}
