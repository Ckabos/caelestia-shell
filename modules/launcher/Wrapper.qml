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
    // Anclado a la izquierda: se esconde deslizándose hacia la izquierda. El
    // fondo (PanelBg) sigue la geometría del panel, no su opacidad, así que si
    // el panel no se aparta queda su rectángulo pintado en pantalla.
    anchors.leftMargin: (-implicitWidth - 5) * offsetScale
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
