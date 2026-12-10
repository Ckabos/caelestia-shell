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

    delegate: ClipItem {
        required property var modelData

        modelData: root.mode === "vault" ? ({
                id: "",
                preview: modelData.label,
                isImage: false
            }) : modelData

        onActivated: {
            if (root.mode === "vault")
                Cliphist.copyText(modelData.content);
            else
                Cliphist.copyEntry(modelData.id);
        }

        onPinRequested: {
            if (root.mode === "vault")
                return;
            // El alias por defecto es la propia preview recortada; se renombra
            // después desde la bóveda.
            Cliphist.pinEntry(modelData.id, modelData.preview.slice(0, 40));
        }

        onDeleteRequested: {
            if (root.mode === "vault")
                Cliphist.removePin(index);
            else
                Cliphist.deleteEntry(modelData.id);
        }
    }
}
