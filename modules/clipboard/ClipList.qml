pragma ComponentBehavior: Bound

import QtQuick
import Caelestia.Config
import Quickshell
import qs.components
import qs.components.containers
import qs.services
import qs.modules.clipboard.items

StyledListView {
    id: root

    // Copiar cierra el panel; fijar y borrar no. Borrar de uno en uno es lo
    // normal, y cerrarse en cada borrado obliga a reabrir cada vez.
    signal picked

    // "history" | "vault" — la bóveda son los fijadores (payloads guardados
    // con alias), separada del historial rotatorio de cliphist.
    property string mode: "history"

    model: ScriptModel {
        values: root.mode === "vault" ? Cliphist.filteredPinned : Cliphist.filteredEntries
        onValuesChanged: root.currentIndex = 0
    }

    spacing: Tokens.spacing.small
    orientation: Qt.Vertical

    preferredHighlightBegin: 0
    preferredHighlightEnd: height
    highlightRangeMode: ListView.ApplyRange
    highlightFollowsCurrentItem: false

    highlight: StyledRect {
        radius: Tokens.rounding.large
        color: Colours.palette.m3secondaryContainer
    }

    // El dato del modelo y lo que ClipItem dibuja no son lo mismo: en la
    // bóveda las filas son {label, content} y ClipItem espera {id, preview,
    // isImage}. Por eso el delegate envuelve: el Item externo recibe el dato
    // del modelo y le pasa dentro el traducido. Asignar `modelData` sobre sí
    // mismo, como estaba, es una referencia circular y no llega a dibujarse.
    delegate: Item {
        id: row

        required property var modelData
        required property int index

        anchors.left: parent?.left
        anchors.right: parent?.right
        implicitHeight: item.implicitHeight

        ClipItem {
            id: item

            // La bóveda pasa su propia imagen por ruta: su contenido ya está en
            // disco, así que no hay que decodificar nada. Antes forzaba
            // isImage a false y por eso un fijador de imagen salía como una
            // fila de texto con su alias, sin vista previa.
            modelData: root.mode === "vault" ? ({
                    id: "",
                    preview: row.modelData.label ?? "",
                    isImage: row.modelData.isImage ?? false,
                    path: row.modelData.path ?? ""
                }) : row.modelData

            onActivated: {
                if (root.mode === "vault")
                    Cliphist.copyPin(row.modelData);
                else
                    Cliphist.copyEntry(row.modelData.id);
                root.picked();
            }

            onPinRequested: {
                if (root.mode === "vault")
                    return;
                // El alias por defecto es la propia preview recortada; se
                // renombra después desde la bóveda.
                Cliphist.pinEntry(row.modelData.id, String(row.modelData.preview ?? "").slice(0, 40), row.modelData.isImage ?? false);
            }

            onDeleteRequested: {
                if (root.mode === "vault")
                    Cliphist.removePin(row.index);
                else
                    Cliphist.deleteEntry(row.modelData.id);
            }
        }
    }
}
