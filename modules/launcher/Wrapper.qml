pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Caelestia.Config
import qs.components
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
        if (shouldBeActive)
            implicitWidth = Qt.binding(() => content.implicitWidth || 630);
        else
            implicitWidth = implicitWidth; // Break binding during close anim
    }

    visible: offsetScale < 1
    // Se esconde deslizándose hacia abajo. El fondo (PanelBg) sigue la
    // geometría del panel, no su opacidad, así que si el panel no se aparta
    // queda su rectángulo pintado en pantalla.
    anchors.bottomMargin: (-implicitHeight - 5) * offsetScale

    // Las apps salen a la izquierda, como siempre; el carrusel de fondos se
    // centra. Se mueve con el margen y no cambiando el anclaje: alternar
    // anchors en caliente da saltos, y así la transición se puede animar.
    readonly property bool wallpaperMode: (content.item as Content)?.wallpaperMode ?? false

    anchors.leftMargin: wallpaperMode ? Math.max(0, (parent.width - implicitWidth) / 2) : 0

    Behavior on anchors.leftMargin {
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
