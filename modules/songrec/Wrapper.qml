pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Caelestia.Config
import qs.components
import qs.services

// Panel del reconocimiento de música. Igual que los demás paneles propios: se
// desliza desde abajo y sólo carga su contenido mientras está visible.
Item {
    id: root

    required property ScreenState screenState

    readonly property bool shouldBeActive: screenState.songrec

    property real offsetScale: shouldBeActive ? 0 : 1

    onShouldBeActiveChanged: {
        if (shouldBeActive) {
            implicitHeight = Qt.binding(() => content.implicitHeight);
            // Abrir el panel es lo que dispara la escucha: así el atajo es uno
            // solo y el estado no puede quedar desacompasado del panel.
            SongRec.start();
        } else {
            implicitHeight = implicitHeight; // romper el binding durante el cierre
            SongRec.stop();
        }
    }

    visible: offsetScale < 1
    anchors.bottomMargin: (-implicitHeight - 5) * offsetScale
    implicitHeight: content.implicitHeight
    implicitWidth: content.implicitWidth || 460
    opacity: 1 - offsetScale

    Behavior on offsetScale {
        Anim {}
    }

    Loader {
        id: content

        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter

        active: root.shouldBeActive || root.visible

        sourceComponent: Content {
            screenState: root.screenState
        }
    }
}
