pragma ComponentBehavior: Bound

import QtQuick
import Caelestia.Config
import qs.components
import qs.services

// Temperatura y condición actuales. Un clic abre el dashboard, donde está el
// pronóstico. Se oculta mientras el servicio no tenga lectura, para no enseñar
// un guion en la barra.
Item {
    id: root

    required property ScreenState screenState

    visible: Weather.temp !== "" && !!Weather.cc
    implicitWidth: visible ? row.implicitWidth : 0
    implicitHeight: visible ? row.implicitHeight : 0

    Row {
        id: row

        anchors.centerIn: parent
        spacing: Tokens.spacing.extraSmall

        MaterialIcon {
            anchors.verticalCenter: parent.verticalCenter
            text: Weather.icon
            color: Colours.palette.m3onSurface
        }

        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            text: Weather.temp
            color: Colours.palette.m3onSurface
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.screenState.dashboard = !root.screenState.dashboard
    }
}
