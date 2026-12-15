pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Caelestia.Config
import qs.components
import qs.utils
import qs.modules.bar.components
import qs.modules.bar.popouts as BarPopouts

Item {
    id: root

    required property ShellScreen screen
    required property ScreenState screenState
    required property BarPopouts.Wrapper popouts
    required property bool fullscreen

    property var entryList: null
    property string edge: "top"

    readonly property bool disabled: Strings.testRegexList(Config.bar.excludedScreens, screen.name)

    readonly property int clampedHeight: Math.max(Config.border.minThickness, implicitHeight)
    readonly property int padding: Math.max(Tokens.padding.small, Config.border.thickness)
    readonly property int contentHeight: Tokens.sizes.bar.innerWidth + padding * 2
    readonly property int exclusiveZone: !disabled && (Config.bar.persistent || screenState.bar) ? contentHeight : Config.border.thickness
    readonly property bool shouldBeVisible: !fullscreen && !disabled && (Config.bar.persistent || screenState.bar || isHovered)
    property bool isHovered

    function closeTray(): void {
        (content.item as Bar)?.closeTray();
    }

    function checkPopout(x: real): void {
        // El visualizador vive fuera del RowLayout, así que la barra no lo
        // encuentra entre sus hijos y cerraría el popout al pasar por encima.
        // Se mira aquí y se reutiliza el panel de audio, que ya trae salida,
        // volumen y dispositivos.
        if (viz.visible && x >= viz.x && x <= viz.x + viz.width) {
            root.popouts.edge = root.edge;
            root.popouts.currentName = "audio";
            root.popouts.currentCenter = Qt.binding(() => viz.x + viz.width / 2);
            root.popouts.hasCurrent = true;
            return;
        }

        (content.item as Bar)?.checkPopout(x);
    }

    function handleWheel(x: real, angleDelta: point): void {
        (content.item as Bar)?.handleWheel(x, angleDelta);
    }

    clip: true
    visible: height > Config.border.thickness
    implicitHeight: fullscreen ? 0 : Config.border.thickness

    states: State {
        name: "visible"
        when: root.shouldBeVisible

        PropertyChanges {
            root.implicitHeight: root.contentHeight
        }
    }

    transitions: [
        Transition {
            from: ""
            to: "visible"

            Anim {
                target: root
                property: "implicitHeight"
            }
        },
        Transition {
            from: "visible"
            to: ""

            Anim {
                target: root
                property: "implicitHeight"
                type: Anim.Emphasized
            }
        }
    ]

    Loader {
        id: content

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom

        active: root.shouldBeVisible

        sourceComponent: Bar {
            height: root.contentHeight
            entryList: root.entryList
            edge: root.edge
            screen: root.screen
            screenState: root.screenState
            popouts: root.popouts
            fullscreen: root.fullscreen
        }
    }

    // Visualizador de audio, sólo en la barra de abajo. Va fuera del RowLayout
    // a propósito: dentro del flujo ocupa sitio a la izquierda y los dos
    // espaciadores dejan de repartir por igual, con lo que el grupo de
    // reproducción se queda descentrado. Anclado aquí no estorba al reparto.
    AudioViz {
        id: viz

        anchors.left: parent.left
        anchors.leftMargin: root.padding + Tokens.padding.large
        anchors.verticalCenter: parent.verticalCenter

        visible: root.edge === "bottom" && root.shouldBeVisible
    }
}
