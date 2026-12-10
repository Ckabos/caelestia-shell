pragma ComponentBehavior: Bound

import QtQuick
import Caelestia.Config
import qs.components
import Caelestia.State
import qs.services

// Notificaciones sin cerrar. Un clic abre la barra lateral, que es donde está
// el historial. Se oculta cuando no hay ninguna.
Item {
    id: root

    required property ScreenState screenState

    readonly property int count: Notifs.notClosed.length

    visible: count > 0
    implicitWidth: visible ? row.implicitWidth : 0
    implicitHeight: visible ? row.implicitHeight : 0

    Row {
        id: row

        anchors.centerIn: parent
        spacing: Tokens.spacing.extraSmall

        MaterialIcon {
            anchors.verticalCenter: parent.verticalCenter
            // En No molestar el icono lo dice, para no creer que no llega nada.
            text: PersistentState.doNotDisturb ? "notifications_off" : "notifications"
            color: PersistentState.doNotDisturb ? Colours.palette.m3onSurfaceVariant : Colours.palette.m3onSurface
        }

        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            text: `${root.count}`
            color: PersistentState.doNotDisturb ? Colours.palette.m3onSurfaceVariant : Colours.palette.m3onSurface
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.screenState.sidebar = !root.screenState.sidebar
    }
}
