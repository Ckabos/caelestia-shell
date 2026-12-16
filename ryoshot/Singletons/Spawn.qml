pragma Singleton

import QtQuick
import Quickshell

// Lanzador de procesos. En Ryoku era su propio servicio; aquí va contra
// Quickshell directamente.
//
// Todo se lanza desprendido: el editor se cierra en cuanto guarda o copia, y
// un proceso hijo atado a él moriría con la ventana (abrir la carpeta de
// capturas, por ejemplo, se cerraría sola).
Singleton {
    // Algunos Process de ryoshot lo pasan como `environment`. Vacío significa
    // heredar el entorno del shell, que es lo que hace falta para que grim,
    // magick y wl-copy encuentren el Wayland display.
    readonly property var env: ({})

    function run(args: list<string>): void {
        if (args && args.length > 0)
            Quickshell.execDetached(args);
    }

    // `opts` sólo lleva una etiqueta para los registros de Ryoku; aquí no se
    // usa, pero se acepta para no tener que tocar las llamadas.
    function runApp(args: list<string>, opts: var): void {
        run(args);
    }
}
