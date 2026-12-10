pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import Caelestia.Config
import qs.components
import qs.components.controls
import qs.services

// Selector de emojis.
//
// Adaptado del plugin omarchy.emojis de Ryoku: se conserva su catálogo de
// 1870 emojis con palabras clave y su búsqueda por subcadena sobre ellas.
//
// Lo que cambia es la acción. El original llamaba a omarchy-menu-emoji-insert,
// que dentro de Ryoku sólo vuelve a abrir el propio panel: la inserción de
// verdad vive en Omarchy, que aquí no está. Así que: Enter copia al
// portapapeles y Shift+Enter lo teclea en la ventana que tenías delante
// (wtype), que es lo que realmente se quiere la mayoría de las veces.
StyledRect {
    id: root

    required property ScreenState screenState

    property var all: []
    property string query: ""
    property int cursor: 0

    readonly property int columns: 12
    readonly property int maxShown: 96

    readonly property var filtered: {
        const needle = query.trim().toLowerCase();
        const out = [];
        for (const item of all) {
            if (!item || !item.e)
                continue;
            if (!needle || String(item.k ?? "").toLowerCase().includes(needle)) {
                out.push(item);
                if (out.length >= maxShown)
                    break;
            }
        }
        return out;
    }

    function pick(type: bool): void {
        const item = filtered[cursor];
        if (!item)
            return;
        // Se cierra antes de teclear: mientras el panel tiene el foco del
        // teclado, wtype escribiría aquí dentro y no en tu ventana.
        root.screenState.emojis = false;
        if (type)
            typeProc.exec(["sh", "-c", `sleep 0.25; wtype -- "$1"`, "_", item.e]);
        else
            copyProc.exec(["wl-copy", "--", item.e]);
    }

    implicitWidth: 620
    implicitHeight: layout.implicitHeight + Tokens.padding.extraLarge * 2

    radius: Tokens.rounding.large
    color: Colours.palette.m3surfaceContainer

    onQueryChanged: cursor = 0

    Component.onCompleted: {
        catalogView.reload();
        Qt.callLater(() => field.forceActiveFocus());
    }

    FileView {
        id: catalogView

        path: `${Quickshell.env("HOME")}/.local/share/caelestia/emojis.json`

        onLoaded: {
            try {
                root.all = JSON.parse(text());
            } catch (e) {
                root.all = [];
            }
        }
    }

    Column {
        id: layout

        anchors.fill: parent
        anchors.margins: Tokens.padding.extraLarge
        spacing: Tokens.spacing.medium

        StyledTextField {
            id: field

            width: parent.width
            placeholderText: "Buscar emoji…"
            onTextChanged: root.query = text

            Keys.onPressed: event => {
                const n = root.filtered.length;
                if (event.key === Qt.Key_Escape) {
                    if (text)
                        text = "";
                    else
                        root.screenState.emojis = false;
                } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                    root.pick(event.modifiers & Qt.ShiftModifier);
                } else if (event.key === Qt.Key_Right) {
                    if (n > 0)
                        root.cursor = (root.cursor + 1) % n;
                } else if (event.key === Qt.Key_Left) {
                    if (n > 0)
                        root.cursor = (root.cursor - 1 + n) % n;
                } else if (event.key === Qt.Key_Down) {
                    if (n > 0)
                        root.cursor = Math.min(n - 1, root.cursor + root.columns);
                } else if (event.key === Qt.Key_Up) {
                    if (n > 0)
                        root.cursor = Math.max(0, root.cursor - root.columns);
                } else {
                    return;
                }
                event.accepted = true;
            }
        }

        StyledText {
            text: root.filtered.length === 0 ? "Sin resultados" : `${root.filtered.length}${root.filtered.length >= root.maxShown ? "+" : ""} · Enter copia · Shift+Enter teclea`
            color: Colours.palette.m3onSurfaceVariant
        }

        Grid {
            columns: root.columns
            spacing: Tokens.spacing.extraSmall

            Repeater {
                model: root.filtered

                StyledRect {
                    id: cell

                    required property var modelData
                    required property int index

                    implicitWidth: 44
                    implicitHeight: 44
                    radius: Tokens.rounding.small
                    color: index === root.cursor ? Colours.palette.m3primaryContainer : "transparent"

                    StyledText {
                        anchors.centerIn: parent
                        text: cell.modelData.e
                        font.pixelSize: 24
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onEntered: root.cursor = cell.index
                        onClicked: mouse => root.pick(mouse.modifiers & Qt.ShiftModifier)
                    }
                }
            }
        }
    }

    Process {
        id: copyProc
    }

    Process {
        id: typeProc
    }
}
