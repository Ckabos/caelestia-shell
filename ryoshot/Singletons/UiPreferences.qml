pragma Singleton

import QtQuick
import Quickshell

// Marca que se estampa en las capturas "embellecidas".
//
// En Ryoku salía de sus ajustes y caía en «力» si no había nada. Aquí el
// respaldo es un rombo, a juego con el visualizador de la barra, y se puede
// cambiar sin tocar código escribiendo markText en ~/.config/ryoku/brand.json,
// que es el archivo que Toolbar.qml y Beautify.qml ya leen.
Singleton {
    readonly property string defaultMark: "◆"

    function brandMark(text: string): string {
        return text && text.length > 0 ? text : defaultMark;
    }
}
