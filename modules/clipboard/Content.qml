pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Caelestia.Config
import qs.components
import qs.components.controls
import qs.services

// Portapapeles: historial de cliphist y bóveda de fijados.
//
// El módulo existía desde la migración pero nada lo abría: no estaba
// registrado como drawer ni tenía atajo, y Mod+V lanzaba el selector de la
// CLI. Esto es lo que faltaba para hacerlo accesible.
//
// La bóveda es lo que la CLI no da: payloads guardados con alias, que
// sobreviven al rotado del historial.
StyledRect {
    id: root

    required property ScreenState screenState

    property string mode: "history"

    // Con 640x460 las entradas largas se cortaban y las miniaturas de imagen
    // dejaban sitio para muy pocas filas. En una pantalla de 1200 de alto
    // sobra espacio: entre las dos barras quedan unos 1100.
    implicitWidth: 920
    implicitHeight: 700

    radius: Tokens.rounding.large
    color: Colours.palette.m3surfaceContainer

    Component.onCompleted: {
        Cliphist.refresh();
        Qt.callLater(() => field.forceActiveFocus());
    }

    Column {
        id: layout

        anchors.fill: parent
        anchors.margins: Tokens.padding.extraLarge
        spacing: Tokens.spacing.medium

        Row {
            width: parent.width
            spacing: Tokens.spacing.medium

            Tab {
                label: "Historial"
                active: root.mode === "history"
                onPicked: root.mode = "history"
            }

            Tab {
                label: `Bóveda (${Cliphist.pinned.length})`
                active: root.mode === "vault"
                onPicked: root.mode = "vault"
            }
        }

        StyledTextField {
            id: field

            width: parent.width
            placeholderText: root.mode === "vault" ? "Buscar en la bóveda…" : "Buscar en el historial…"
            onTextChanged: Cliphist.query = text

            Keys.onPressed: event => {
                if (event.key === Qt.Key_Escape) {
                    if (text)
                        text = "";
                    else
                        root.screenState.clipboard = false;
                } else if (event.key === Qt.Key_Tab) {
                    root.mode = root.mode === "history" ? "vault" : "history";
                } else if (event.key === Qt.Key_Down) {
                    list.incrementCurrentIndex();
                } else if (event.key === Qt.Key_Up) {
                    list.decrementCurrentIndex();
                } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                    const item = list.itemAtIndex(list.currentIndex);
                    if (item)
                        list.activateCurrent();
                } else {
                    return;
                }
                event.accepted = true;
            }
        }

        StyledText {
            visible: list.count === 0
            text: root.mode === "vault" ? "Nada fijado todavía" : "El historial está vacío"
            color: Colours.palette.m3onSurfaceVariant
        }

        ClipList {
            id: list

            function activateCurrent(): void {
                const entries = root.mode === "vault" ? Cliphist.filteredPinned : Cliphist.filteredEntries;
                const item = entries[currentIndex];
                if (!item)
                    return;
                if (root.mode === "vault")
                    Cliphist.copyText(item.content);
                else
                    Cliphist.copyEntry(item.id);
                root.screenState.clipboard = false;
            }

            width: parent.width
            height: parent.height - y
            mode: root.mode
            clip: true

            onPicked: root.screenState.clipboard = false
        }
    }

    component Tab: StyledRect {
        required property string label
        required property bool active

        signal picked

        implicitWidth: tabText.implicitWidth + Tokens.padding.extraLarge * 2
        implicitHeight: tabText.implicitHeight + Tokens.padding.small * 2
        radius: Tokens.rounding.full
        color: active ? Colours.palette.m3primaryContainer : Colours.palette.m3surfaceContainerHigh

        StyledText {
            id: tabText

            anchors.centerIn: parent
            text: parent.label
            color: parent.active ? Colours.palette.m3onPrimaryContainer : Colours.palette.m3onSurfaceVariant
        }

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.picked()
        }
    }
}
