import QtQuick
import QtQuick.Layouts
import Caelestia.Config
import qs.components
import qs.services

// Pista actual y controles. En la barra el título va recortado; aquí cabe
// entero, que es la razón de que este popout exista.
ColumnLayout {
    id: root

    readonly property var player: Players.active

    spacing: Tokens.spacing.small

    StyledText {
        Layout.maximumWidth: 320
        elide: Text.ElideRight
        text: root.player?.trackTitle ?? "Nada sonando"
    }

    StyledText {
        Layout.maximumWidth: 320
        elide: Text.ElideRight
        visible: !!root.player?.trackArtist
        text: root.player?.trackArtist ?? ""
        color: Colours.palette.m3onSurfaceVariant
    }

    StyledText {
        Layout.maximumWidth: 320
        elide: Text.ElideRight
        visible: !!root.player?.trackAlbum
        text: root.player?.trackAlbum ?? ""
        color: Colours.palette.m3outlineVariant
    }

    RowLayout {
        spacing: Tokens.spacing.medium

        Ctl {
            icon: "skip_previous"
            allowed: root.player?.canGoPrevious ?? false
            onTriggered: root.player?.previous()
        }

        Ctl {
            icon: root.player?.isPlaying ? "pause" : "play_arrow"
            allowed: root.player?.canTogglePlaying ?? false
            onTriggered: root.player?.togglePlaying()
        }

        Ctl {
            icon: "skip_next"
            allowed: root.player?.canGoNext ?? false
            onTriggered: root.player?.next()
        }
    }

    component Ctl: MaterialIcon {
        required property string icon
        required property bool allowed

        signal triggered

        text: icon
        color: allowed ? Colours.palette.m3onSurface : Colours.palette.m3outlineVariant

        MouseArea {
            anchors.fill: parent
            enabled: parent.allowed
            cursorShape: Qt.PointingHandCursor
            onClicked: parent.triggered()
        }
    }
}
