pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Caelestia.Config
import qs.components
import qs.services

// Panel de Dropbox: estado, uso de la cuota y últimos archivos sincronizados.
// Adaptado de omarchy.dropbox. Sin Dropbox instalado lo dice y no finge datos.
StyledRect {
    id: root

    required property ScreenState screenState

    function human(n: real): string {
        if (n >= 1e12)
            return (n / 1e12).toFixed(1) + " TB";
        if (n >= 1e9)
            return (n / 1e9).toFixed(1) + " GB";
        if (n >= 1e6)
            return (n / 1e6).toFixed(1) + " MB";
        if (n >= 1e3)
            return (n / 1e3).toFixed(1) + " kB";
        return `${Math.round(n)} B`;
    }

    implicitWidth: 480
    implicitHeight: layout.implicitHeight + Tokens.padding.extraLarge * 2

    radius: Tokens.rounding.large
    color: Colours.palette.m3surfaceContainer

    Component.onCompleted: Dropbox.refresh()

    Column {
        id: layout

        anchors.fill: parent
        anchors.margins: Tokens.padding.extraLarge
        spacing: Tokens.spacing.medium

        StyledText {
            text: "Dropbox"
            color: Colours.palette.m3onSurface
            font: Tokens.font.body.builders.large.build()
        }

        StyledText {
            text: Dropbox.installed ? (Dropbox.statusText || (Dropbox.running ? "En marcha" : "Detenido")) : "No está instalado"
            color: Dropbox.installed ? Colours.palette.m3onSurfaceVariant : Colours.palette.m3outlineVariant
        }

        StyledText {
            visible: Dropbox.plan !== ""
            text: `Plan ${Dropbox.plan}`
            color: Colours.palette.m3onSurfaceVariant
        }

        // Barra de cuota, sólo cuando se conoce.
        Column {
            visible: Dropbox.quotaKnown
            width: parent.width
            spacing: Tokens.spacing.extraSmall

            StyledText {
                text: `${root.human(Dropbox.usedBytes)} de ${root.human(Dropbox.quotaBytes)}  ·  ${Math.round(Dropbox.usagePercent)} %`
                color: Colours.palette.m3onSurface
            }

            StyledRect {
                width: parent.width
                implicitHeight: 8
                radius: Tokens.rounding.full
                color: Colours.palette.m3surfaceContainerHighest

                StyledRect {
                    width: parent.width * Math.min(1, Dropbox.usagePercent / 100)
                    height: parent.height
                    radius: parent.radius
                    color: Colours.palette.m3primary
                }
            }
        }

        StyledText {
            visible: Dropbox.files.length > 0
            text: "Sincronizados hace poco"
            color: Colours.palette.m3onSurfaceVariant
        }

        Repeater {
            model: Dropbox.files

            StyledText {
                required property var modelData

                width: layout.width
                elide: Text.ElideMiddle
                text: `· ${modelData.name ?? modelData}`
                color: Colours.palette.m3onSurface
            }
        }
    }
}
