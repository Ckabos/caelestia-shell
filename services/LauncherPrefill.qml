pragma Singleton

import Quickshell

// Texto con el que abrir el lanzador ya escrito.
//
// El selector de fondos no es un panel aparte: vive dentro del lanzador y se
// llega a él escribiendo ">wallpaper ". Para que un atajo lo abra directo hace
// falta sembrar ese texto antes de que aparezca, y eso necesita un sitio donde
// dejarlo que vean tanto el IPC como el lanzador.
//
// Se consume una sola vez: `take()` devuelve el valor y lo borra, de modo que
// la siguiente apertura normal del lanzador sale limpia.
Singleton {
    id: root

    property string pending: ""

    function take(): string {
        const text = root.pending;
        root.pending = "";
        return text;
    }
}
