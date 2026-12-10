pragma ComponentBehavior: Bound

import QtQuick
import Caelestia.Config
import Quickshell
import qs.components
import qs.components.containers
import qs.services
import qs.modules.revshells.items

StyledListView {
    id: root

    model: ScriptModel {
        values: RevShells.filtered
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

    delegate: ShellItem {
        required property var modelData

        modelData: modelData
        onActivated: RevShells.copyPayload(modelData.tpl, modelData.name)
    }
}
