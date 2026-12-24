pragma ComponentBehavior: Bound

import QtQuick
import Caelestia
import Caelestia.Config
import Caelestia.I18n
import qs.components
import qs.components.controls
import qs.services
import qs.modules.launcher.services

Item {
    id: root

    required property ScreenState screenState
    required property var panels
    required property real maxHeight

    // Lo consulta el Wrapper para decidir dónde colocarse: la lista de apps se
    // abre a la izquierda y el carrusel de fondos centrado.
    readonly property bool wallpaperMode: list.showWallpapers

    readonly property int padding: Tokens.padding.large
    readonly property int rounding: Tokens.rounding.extraLarge

    implicitWidth: listWrapper.width + padding * 2
    // En modo fondos se reserva la franja del interruptor: sin sumarla, queda
    // fuera del panel y el recorte se lo come.
    implicitHeight: search.height + listWrapper.height + padding + search.anchors.bottomMargin
        + (wallpaperMode ? autoToggle.implicitHeight + padding : 0)

    Item {
        id: listWrapper

        implicitWidth: list.width
        implicitHeight: list.height + root.padding

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: search.top
        anchors.bottomMargin: root.padding

        ContentList {
            id: list

            content: root
            screenState: root.screenState
            panels: root.panels
            maxHeight: root.maxHeight - search.implicitHeight - root.padding * 3
            search: search
            padding: root.padding
            rounding: root.rounding
        }
    }

    // Interruptor de la rotación automática. Sólo en el modo fondos: en la
    // lista de aplicaciones no pinta nada.
    //
    // Va sobre el carrusel y no junto a la búsqueda para no tocar el layout,
    // que ya se ajusta solo al alto de las miniaturas.
    StyledRect {
        id: autoToggle

        visible: root.wallpaperMode
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.topMargin: root.padding
        anchors.rightMargin: root.padding

        implicitWidth: autoRow.implicitWidth + Tokens.padding.large * 2
        implicitHeight: autoRow.implicitHeight + Tokens.padding.small * 2
        radius: Tokens.rounding.full

        color: WallpaperAuto.enabled ? Colours.palette.m3primaryContainer : Colours.palette.m3surfaceContainerHigh

        Behavior on color {
            CAnim {}
        }

        Row {
            id: autoRow

            anchors.centerIn: parent
            spacing: Tokens.spacing.small

            MaterialIcon {
                anchors.verticalCenter: parent.verticalCenter
                text: WallpaperAuto.enabled ? "autorenew" : "pause"
                color: WallpaperAuto.enabled ? Colours.palette.m3onPrimaryContainer : Colours.palette.m3onSurfaceVariant
            }

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                text: WallpaperAuto.enabled ? `Automático · ${WallpaperAuto.intervalMinutes} min` : "Manual"
                color: WallpaperAuto.enabled ? Colours.palette.m3onPrimaryContainer : Colours.palette.m3onSurfaceVariant
            }
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            acceptedButtons: Qt.LeftButton | Qt.RightButton

            // Rueda y clic derecho ajustan el intervalo sin salir del panel.
            onClicked: event => {
                if (event.button === Qt.RightButton)
                    WallpaperAuto.setInterval(WallpaperAuto.intervalMinutes >= 240 ? 15 : WallpaperAuto.intervalMinutes * 2);
                else
                    WallpaperAuto.toggle();
            }

            onWheel: event => {
                const paso = event.angleDelta.y > 0 ? 15 : -15;
                WallpaperAuto.setInterval(WallpaperAuto.intervalMinutes + paso);
            }
        }
    }

    SearchBar {
        id: search

        objectName: "launcherSearch"

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: root.padding
        anchors.bottomMargin: CUtils.clamp(root.padding - Config.border.thickness, 0, root.padding)

        topPadding: Math.round((Tokens.padding.medium + Tokens.padding.large) / 2)
        bottomPadding: Math.round((Tokens.padding.medium + Tokens.padding.large) / 2)

        placeholderText: Tr.tr("Type \"%1\" for commands").arg(GlobalConfig.launcher.actionPrefix)

        onAccepted: {
            const currentItem = list.currentList?.currentItem;
            if (currentItem) {
                if (list.showWallpapers) {
                    if (Colours.scheme === "dynamic" && currentItem.modelData.path !== Wallpapers.actualCurrent)
                        Wallpapers.previewColourLock = true;
                    Wallpapers.setWallpaper(currentItem.modelData.path);
                    root.screenState.launcher = false;
                } else if (text.startsWith(GlobalConfig.launcher.actionPrefix)) {
                    if (text.startsWith(`${GlobalConfig.launcher.actionPrefix}calc `))
                        currentItem.onClicked();
                    else
                        currentItem.modelData.onClicked(list.currentList);
                } else {
                    Apps.launch(currentItem.modelData);
                    root.screenState.launcher = false;
                }
            }
        }

        Keys.onUpPressed: list.currentList?.decrementCurrentIndex()
        Keys.onDownPressed: list.currentList?.incrementCurrentIndex()

        Keys.onEscapePressed: root.screenState.launcher = false

        Keys.onPressed: event => {
            if (!GlobalConfig.launcher.vimKeybinds)
                return;

            if (event.modifiers & Qt.ControlModifier) {
                if (event.key === Qt.Key_J || event.key === Qt.Key_N) {
                    list.currentList?.incrementCurrentIndex();
                    event.accepted = true;
                } else if (event.key === Qt.Key_K || event.key === Qt.Key_P) {
                    list.currentList?.decrementCurrentIndex();
                    event.accepted = true;
                }
            } else if (event.key === Qt.Key_Tab) {
                list.currentList?.incrementCurrentIndex();
                event.accepted = true;
            } else if (event.key === Qt.Key_Backtab || (event.key === Qt.Key_Tab && (event.modifiers & Qt.ShiftModifier))) {
                list.currentList?.decrementCurrentIndex();
                event.accepted = true;
            }
        }

        Component.onCompleted: {
            forceActiveFocus();

            // Si un atajo dejó una búsqueda sembrada, se recoge aquí. `take()`
            // la borra al leerla, así la siguiente apertura normal del lanzador
            // sale en blanco.
            const seeded = LauncherPrefill.take();
            if (seeded) {
                text = seeded;
                cursorPosition = text.length;
            }
        }

        Connections {
            function onLauncherChanged(): void {
                if (!root.screenState.launcher)
                    search.text = "";
            }

            function onSessionChanged(): void {
                if (!root.screenState.session)
                    search.forceActiveFocus();
            }

            target: root.screenState
        }
    }
}
