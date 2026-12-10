pragma ComponentBehavior: Bound

import QtQuick
import Caelestia.Config
import qs.components
import qs.services

// Lo que suena. Un clic pausa o reanuda; la rueda pasa de pista.
//
// Se oculta cuando no hay reproductor: en una barra horizontal el título es lo
// que más espacio come, y dejarlo vacío descoloca todo lo que tiene al lado.
Item {
    id: root

    required property ScreenState screenState

    readonly property var player: Players.active
    readonly property string title: player?.trackTitle ?? ""
    readonly property string artist: player?.trackArtist ?? ""

    // Recortar: un título largo no puede empujar al reloj fuera de la barra.
    readonly property int maxTextWidth: 220

    visible: !!player && title !== ""
    implicitWidth: visible ? row.implicitWidth : 0
    implicitHeight: visible ? row.implicitHeight : 0

    Row {
        id: row

        anchors.centerIn: parent
        spacing: Tokens.spacing.extraSmall

        MaterialIcon {
            anchors.verticalCenter: parent.verticalCenter
            text: root.player?.isPlaying ? "pause" : "play_arrow"
            color: root.player?.isPlaying ? Colours.palette.m3primary : Colours.palette.m3onSurfaceVariant
        }

        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, root.maxTextWidth)
            elide: Text.ElideRight
            text: root.artist ? `${root.title} — ${root.artist}` : root.title
            color: Colours.palette.m3onSurface
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton

        onClicked: mouse => {
            if (mouse.button === Qt.RightButton)
                root.screenState.dashboard = !root.screenState.dashboard;
            else if (root.player?.canTogglePlaying)
                root.player.togglePlaying();
        }

        onWheel: wheel => {
            const p = root.player;
            if (!p)
                return;
            if (wheel.angleDelta.y < 0 && p.canGoNext)
                p.next();
            else if (wheel.angleDelta.y > 0 && p.canGoPrevious)
                p.previous();
        }
    }
}
