import QtQuick
import QtQuick.Layouts
import Caelestia.Config
import Caelestia.State
import qs.components
import qs.services

// Las últimas notificaciones. El historial completo está en la barra lateral.
ColumnLayout {
    id: root

    readonly property int shown: 4

    spacing: Tokens.spacing.small

    StyledText {
        text: PersistentState.doNotDisturb ? `${Notifs.notClosed.length} sin leer · No molestar` : `${Notifs.notClosed.length} sin leer`
        color: Colours.palette.m3onSurfaceVariant
    }

    Repeater {
        model: Notifs.notClosed.slice(0, root.shown)

        StyledText {
            required property var modelData

            Layout.maximumWidth: 320
            elide: Text.ElideRight
            text: `${modelData.appName || "—"}  ·  ${modelData.summary || ""}`
        }
    }

    StyledText {
        visible: Notifs.notClosed.length > root.shown
        text: `y ${Notifs.notClosed.length - root.shown} más`
        color: Colours.palette.m3outlineVariant
    }
}
