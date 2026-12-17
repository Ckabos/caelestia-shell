pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Caelestia.Config
import qs.components
import qs.services
import qs.modules.launcher.services

Item {
    id: root

    required property ShellScreen screen
    required property ScreenState screenState
    required property var panels

    readonly property bool shouldBeActive: screenState.launcher && Config.launcher.enabled

    readonly property real maxHeight: {
        // La barra ocupa el borde superior, así que no cuenta como espacio libre.
        let max = screen.height - panels.bar.implicitHeight - Config.border.thickness * 2 + Tokens.padding.extraLarge;
        if (screenState.dashboard)
            max -= panels.dashboard.nonAnimHeight;
        return max;
    }

    property real offsetScale: shouldBeActive ? 0 : 1

    onShouldBeActiveChanged: {
        if (shouldBeActive) {
            implicitWidth = Qt.binding(() => content.implicitWidth || 630);
            // Se mira antes de que Content lo consuma, para colocar el panel ya
            // en su sitio en lugar de moverlo cuando aparece.
            seededWallpaper = LauncherPrefill.pending.startsWith(`${Config.launcher.actionPrefix}wallpaper`);
        } else {
            implicitWidth = implicitWidth; // Break binding during close anim
        }
    }

    visible: offsetScale < 1
    // Se esconde deslizándose hacia abajo. El fondo (PanelBg) sigue la
    // geometría del panel, no su opacidad, así que si el panel no se aparta
    // queda su rectángulo pintado en pantalla.
    anchors.bottomMargin: (-implicitHeight - 5) * offsetScale

    // Las apps salen a la izquierda, como siempre; el carrusel de fondos se
    // centra. Se mueve con el margen y no cambiando el anclaje: alternar
    // anchors en caliente da saltos.
    //
    // El modo se adelanta mirando el texto que sembró el atajo, porque
    // `Content` todavía no existe cuando el panel empieza a aparecer: leyendo
    // sólo de él, se abría a la izquierda y se deslizaba al centro a la vista.
    property bool seededWallpaper: false

    readonly property bool wallpaperMode: content.item ? ((content.item as Content).wallpaperMode ?? false) : seededWallpaper

    anchors.leftMargin: wallpaperMode ? Math.max(0, (parent.width - implicitWidth) / 2) : 0

    // Sólo anima el cambio de modo con el panel ya abierto. Durante la
    // apertura la posición debe quedar puesta de una vez, sin recorrido.
    Behavior on anchors.leftMargin {
        enabled: root.offsetScale === 0
        Anim {}
    }
    implicitHeight: content.implicitHeight
    implicitWidth: content.implicitWidth || 630 // Hard coded fallback for first open
    opacity: 1 - offsetScale

    Component.onCompleted: Qt.callLater(() => Apps) // Load apps on init

    Behavior on offsetScale {
        Anim {}
    }

    Loader {
        id: content

        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom

        active: root.shouldBeActive || root.visible

        sourceComponent: Content {
            screenState: root.screenState
            panels: root.panels
            maxHeight: root.maxHeight
        }
    }
}
