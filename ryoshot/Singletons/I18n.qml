pragma Singleton

import QtQuick
import Quickshell

// Traducción. En Ryoku esto venía de su propio módulo; aquí los textos se
// devuelven tal cual.
//
// No se enchufa al gettext de Caelestia a propósito: ese vive dentro del
// plugin C++ y ryoshot es un shell aparte que se lanza suelto. Devolver el
// original deja la puerta abierta a traducirlo luego sin tocar las 139
// llamadas repartidas por los archivos.
//
// El valor devuelto es una cadena de QML, así que el `.arg()` encadenado que
// usa ryoshot (`tr("Saved to %1").arg(ruta)`) sigue funcionando igual.
Singleton {
    function tr(text: string): string {
        return text;
    }
}
