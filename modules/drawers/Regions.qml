pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Caelestia.Config
import qs.modules.bar as Bar

Region {
    id: root

    required property Bar.BarWrapper bar
    required property Bar.BarWrapper bottomBar
    required property Panels panels
    required property var win

    readonly property real borderThickness: win.contentItem.Config.border.thickness
    readonly property real clampedThickness: win.contentItem.Config.border.clampedThickness

    x: clampedThickness + win.dragMaskPadding
    y: bar.clampedHeight + win.dragMaskPadding
    width: win.width - clampedThickness * 2 - win.dragMaskPadding * 2
    height: win.height - bar.clampedHeight - bottomBar.clampedHeight - win.dragMaskPadding * 2
    intersection: Intersection.Xor

    R {
        panel: root.panels.dashboard
        y: root.win.height - height
        height: panel.height * (1 - root.panels.dashboard.offsetScale) + root.borderThickness
    }

    // El lanzador ya no se esconde hacia la izquierda sino hacia abajo, así que
    // la zona que acepta clics tiene que encoger por abajo y no por el lado:
    // con la regla anterior se quedaba recogiendo pulsaciones donde ya no hay
    // panel mientras se cierra.
    //
    // Y se descuenta la barra inferior: el panel se apoya encima de ella, no en
    // el fondo de la ventana. Sin restarla, la región quedaba desplazada hacia
    // abajo y la franja superior del panel no recogía clics; ahí cualquier
    // control se volvía un clic "fuera" y cerraba el lanzador en vez de pulsar.
    R {
        panel: root.panels.launcher
        y: root.win.height - root.bottomBar.clampedHeight - height
        height: panel.height * (1 - root.panels.launcher.offsetScale) + root.borderThickness
    }

    R {
        id: sessionRegion

        panel: root.panels.sessionWrapper
        x: root.win.width - width
        width: panel.width * (1 - root.panels.session.offsetScale) + root.borderThickness + sidebarRegion.width
    }

    R {
        id: sidebarRegion

        panel: root.panels.sidebar
        x: root.win.width - width
        width: panel.width * (1 - root.panels.sidebar.offsetScale) + root.borderThickness
    }

    R {
        panel: root.panels.osdWrapper
        x: root.win.width - width
        width: panel.width * (1 - root.panels.osd.offsetScale) + root.borderThickness + sessionRegion.width
    }

    R {
        panel: root.panels.notifications
        y: 0
        height: panel.height + root.borderThickness
    }

    R {
        panel: root.panels.utilities
        y: root.win.height - height
        height: panel.height * (1 - root.panels.utilities.offsetScale) + root.borderThickness
    }

    R {
        panel: root.panels.popoutsWrapper
        height: panel.height * (1 - root.panels.popoutsWrapper.offsetScale)
    }

    // Paneles propios. Sin su región aquí los clics los atraviesan: van a la
    // ventana de debajo, el HyprlandFocusGrab lo lee como foco perdido y
    // cierra el panel. Se usa la forma simple del componente: panel.y ya sigue
    // la animación de deslizamiento, así que no hace falta sobrescribir nada.
    R {
        panel: root.panels.clipboard
    }

    R {
        panel: root.panels.emojis
    }

    R {
        panel: root.panels.reminders
    }

    R {
        panel: root.panels.revshells
    }

    R {
        panel: root.panels.agents
    }

    R {
        panel: root.panels.tailscale
    }

    R {
        panel: root.panels.dropbox
    }

    R {
        panel: root.panels.songrec
    }

    R {
        panel: root.panels.keybinds
    }

    R {
        panel: root.panels.worldclock
    }

    R {
        panel: root.panels.wifiqr
    }

    R {
        panel: root.panels.speedtest
    }

    R {
        panel: root.panels.diskSpeedtest
    }

    component R: Region {
        required property Item panel

        x: panel.x + root.borderThickness
        y: panel.y + root.bar.implicitHeight
        width: panel.width
        height: panel.height
        intersection: Intersection.Subtract
    }
}
