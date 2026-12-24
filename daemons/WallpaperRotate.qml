pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

// Rota el fondo cuando la rotación automática está activada.
//
// El temporizador vive aquí y no en el singleton WallpaperAuto porque los
// singletons de QML sólo se instancian cuando algo los referencia, y a aquel
// sólo lo usa el lanzador: con el panel cerrado nunca llegaba a rotar. Este
// daemon está vivo desde que arranca el shell.
Scope {
    id: root

    Timer {
        running: WallpaperAuto.enabled
        repeat: true
        triggeredOnStart: false
        interval: Math.max(60, WallpaperAuto.intervalMinutes * 60) * 1000
        onTriggered: proc.running = true
    }

    // Hay que pasarle el directorio: sin él la CLI mira en ~/Pictures/Wallpapers
    // y aquí los fondos están en ~/Imágenes/Wallpapers, así que fallaba con
    // "No valid wallpapers found" y la rotación no hacía nada.
    //
    // La ruta sale de XDG_PICTURES_DIR, que es lo que distingue una carpeta de
    // otra según el idioma del sistema; si no está, se usa el valor de siempre.
    Process {
        id: proc

        command: ["sh", "-c", `. "\${XDG_CONFIG_HOME:-$HOME/.config}/user-dirs.dirs" 2>/dev/null; exec caelestia wallpaper -r "\${XDG_PICTURES_DIR:-$HOME/Pictures}/Wallpapers"`]
    }

}
