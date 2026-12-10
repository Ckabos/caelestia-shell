pragma ComponentBehavior: Bound

import QtQuick
import Caelestia.Config
import qs.components
import qs.services

// Mensajes de Claude Code de hoy. Un clic abre el panel con el detalle.
//
// Se oculta mientras el servicio no tenga datos: recorrer las transcripciones
// tarda ~1 s, y un hueco vacío en la barra desconcierta más que ayudar.
Item {
    id: root

    required property ScreenState screenState

    visible: Agents.ready && Agents.todayMessages > 0
    implicitWidth: visible ? row.implicitWidth : 0
    implicitHeight: visible ? row.implicitHeight : 0

    Row {
        id: row

        anchors.centerIn: parent
        spacing: Tokens.spacing.extraSmall

        MaterialIcon {
            anchors.verticalCenter: parent.verticalCenter
            text: "smart_toy"
            color: Colours.palette.m3tertiary
        }

        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            text: `${Agents.todayMessages}`
            color: Colours.palette.m3tertiary
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.screenState.agents = !root.screenState.agents
    }
}
