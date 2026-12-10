//@ pragma DefaultEnv QSG_RENDER_LOOP = threaded

import QtQuick
import Quickshell
import Quickshell.Io

// Notas fijadas al escritorio: imágenes flotantes que se arrastran y se
// redimensionan, encima de todo.
//
// Adaptado de ryopin (Ryoku). Se conserva su idea central: los PNG del
// directorio SON el estado, no hay base de datos. Un archivo .poke cambia cada
// vez que se añade uno, y vigilarlo basta para mantener la lista al día.
//
// Se lanza aparte del shell principal (`qs -c pins`) porque es una capa de
// escritorio, no un drawer: no debe compartir la máscara de entrada ni el
// captador de foco de Caelestia.
ShellRoot {
    id: root

    property var pins: []

    readonly property var firstScreen: Quickshell.screens.length > 0 ? Quickshell.screens[0] : null
    readonly property string pinsDir: `${Quickshell.env("XDG_RUNTIME_DIR") || "/tmp"}/caelestia/pins`

    function parseLines(text: string): var {
        const out = [];
        for (const line of String(text || "").split("\n")) {
            const p = line.trim();
            if (p.length > 0)
                out.push(p);
        }
        return out;
    }

    // Reconciliar contra la lista de PNG. Las rutas que ya existían conservan su
    // objeto, así que una nota viva mantiene dónde la arrastraste y su zoom.
    // Directorio vacío = no queda ninguna, y el proceso se va en vez de quedarse
    // ocupando memoria.
    function rebuild(paths: var): void {
        const byPath = {};
        for (const p of root.pins)
            byPath[p.path] = p;

        const next = [];
        for (let j = 0; j < paths.length; j++)
            next.push(byPath[paths[j]] ?? {
                path: paths[j],
                index: j
            });

        root.pins = next;
        if (root.pins.length === 0)
            Qt.quit();
    }

    function relist(): void {
        lister.running = true;
    }

    function removePin(path: string): void {
        Quickshell.execDetached(["rm", "-f", path]);
        root.pins = root.pins.filter(p => p.path !== path);
        if (root.pins.length === 0)
            Qt.quit();
        else
            relist();
    }

    Component.onCompleted: root.relist()

    Process {
        id: lister

        command: ["sh", "-c", 'ls -1 "$1"/pin-*.png 2>/dev/null || true', "sh", root.pinsDir]
        stdout: StdioCollector {
            id: listOut
        }
        onExited: root.rebuild(root.parseLines(listOut.text))
    }

    FileView {
        path: `${root.pinsDir}/.poke`
        watchChanges: true
        printErrors: false
        onLoaded: root.relist()
        onFileChanged: reload()
    }

    Variants {
        model: root.pins

        Pin {
            required property var modelData

            entry: modelData
            screen: root.firstScreen
            onClosed: path => root.removePin(path)
        }
    }
}
