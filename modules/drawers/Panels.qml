import QtQuick
import Quickshell
import Caelestia.Config
import qs.components
import qs.modules.bar as Bar
import qs.modules.dashboard as Dashboard
import qs.modules.launcher as Launcher
import qs.modules.reminders as RemindersPanel
import qs.modules.speedtest as SpeedTestPanel
import qs.modules.agents as AgentsPanel
import qs.modules.dropbox as DropboxPanel
import qs.modules.clipboard as ClipboardPanel
import qs.modules.emojis as EmojisPanel
import qs.modules.worldclock as WorldClockPanel
import qs.modules.keybinds as KeybindsPanel
import qs.modules.songrec as SongRecPanel
import qs.modules.tailscale as TailscalePanel
import qs.modules.wifiqr as WifiQrPanel
import qs.modules.revshells as RevShellsPanel
import qs.modules.notifications as Notifications
import qs.modules.osd as Osd
import qs.modules.session as Session
import qs.modules.sidebar as Sidebar
import qs.modules.utilities as Utilities
import qs.modules.bar.popouts as BarPopouts
import qs.modules.utilities.toasts as Toasts

Item {
    id: root

    required property ShellScreen screen
    required property ScreenState screenState
    required property Bar.BarWrapper bar
    required property Bar.BarWrapper bottomBar
    required property real borderThickness

    readonly property alias osd: osd
    readonly property alias osdWrapper: osdWrapper
    readonly property alias notifications: notifications
    readonly property alias session: session
    readonly property alias sessionWrapper: sessionWrapper
    readonly property alias launcher: launcher
    readonly property alias dashboard: dashboard
    readonly property alias reminders: reminders
    readonly property alias speedtest: speedtest
    readonly property alias diskSpeedtest: diskSpeedtest
    readonly property alias wifiqr: wifiqr
    readonly property alias agents: agents
    readonly property alias tailscale: tailscale
    readonly property alias dropbox: dropbox
    readonly property alias worldclock: worldclock
    readonly property alias keybinds: keybinds
    readonly property alias songrec: songrec
    readonly property alias emojis: emojis
    readonly property alias clipboard: clipboard
    readonly property alias revshells: revshells
    readonly property alias popouts: popoutsWrapper.content
    readonly property alias popoutsWrapper: popoutsWrapper
    readonly property alias utilities: utilities
    readonly property alias toasts: toasts
    readonly property alias sidebar: sidebar

    anchors.fill: parent
    anchors.margins: borderThickness
    anchors.topMargin: bar.implicitHeight
    anchors.bottomMargin: bottomBar.implicitHeight

    Item {
        id: osdWrapper

        anchors.verticalCenter: parent.verticalCenter
        anchors.right: parent.right
        anchors.rightMargin: sessionWrapper.anchors.rightMargin + session.width * (1 - session.offsetScale)
        clip: sidebar.visible || session.visible

        implicitWidth: osd.implicitWidth * (1 - osd.offsetScale)
        implicitHeight: osd.implicitHeight

        Osd.Wrapper {
            id: osd

            screen: root.screen
            screenState: root.screenState
            sidebarOrSessionVisible: sidebar.visible || session.visible

            anchors.verticalCenter: parent.verticalCenter
            anchors.right: parent.right
        }
    }

    Notifications.Wrapper {
        id: notifications

        screenState: root.screenState
        sidebarPanel: sidebar
        osdPanel: osdWrapper
        sessionPanel: sessionWrapper
        utilitiesPanel: utilities

        anchors.top: parent.top
        anchors.right: parent.right
    }

    Item {
        id: sessionWrapper

        anchors.verticalCenter: parent.verticalCenter
        anchors.right: parent.right
        anchors.rightMargin: sidebar.width * (1 - sidebar.offsetScale)
        clip: sidebar.visible

        implicitWidth: session.implicitWidth * (1 - session.offsetScale)
        implicitHeight: session.implicitHeight

        Session.Wrapper {
            id: session

            screenState: root.screenState
            sidebarVisible: sidebar.visible

            anchors.verticalCenter: parent.verticalCenter
            anchors.right: parent.right
        }
    }

    Launcher.Wrapper {
        id: launcher

        screen: root.screen
        screenState: root.screenState
        panels: root

        // Anclado abajo a la izquierda. En modo fondos se desplaza al centro
        // con un margen (ver Wrapper): el carrusel se reparte a ambos lados y
        // caben bastantes más, mientras que la lista de apps se queda donde
        // estaba.
        anchors.left: parent.left
        anchors.bottom: parent.bottom
    }

    RevShellsPanel.Wrapper {
        id: revshells

        screenState: root.screenState

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
    }

    RemindersPanel.Wrapper {
        id: reminders

        screenState: root.screenState

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
    }

    SpeedTestPanel.Wrapper {
        id: speedtest

        screenState: root.screenState
        mode: "network"
        shouldBeActive: root.screenState.speedtest

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
    }

    ClipboardPanel.Wrapper {
        id: clipboard

        screenState: root.screenState

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
    }

    EmojisPanel.Wrapper {
        id: emojis

        screenState: root.screenState

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
    }

    WorldClockPanel.Wrapper {
        id: worldclock

        screenState: root.screenState

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
    }

    SongRecPanel.Wrapper {
        id: songrec

        screenState: root.screenState

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
    }

    KeybindsPanel.Wrapper {
        id: keybinds

        screenState: root.screenState

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
    }

    DropboxPanel.Wrapper {
        id: dropbox

        screenState: root.screenState

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
    }

    TailscalePanel.Wrapper {
        id: tailscale

        screenState: root.screenState

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
    }

    AgentsPanel.Wrapper {
        id: agents

        screenState: root.screenState

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
    }

    WifiQrPanel.Wrapper {
        id: wifiqr

        screenState: root.screenState

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
    }

    SpeedTestPanel.Wrapper {
        id: diskSpeedtest

        screenState: root.screenState
        mode: "disk"
        shouldBeActive: root.screenState.diskSpeedtest

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
    }

    Dashboard.Wrapper {
        id: dashboard

        screenState: root.screenState

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
    }

    BarPopouts.ClipWrapper {
        id: popoutsWrapper

        screen: root.screen
        borderThickness: root.borderThickness
    }

    Utilities.Wrapper {
        id: utilities

        screenState: root.screenState
        sidebar: sidebar
        popouts: popoutsWrapper.content

        anchors.bottom: parent.bottom
        anchors.right: parent.right
    }

    Toasts.Toasts {
        id: toasts

        anchors.bottom: sidebar.visible ? parent.bottom : utilities.top
        anchors.right: sidebar.left
        anchors.margins: Tokens.padding.medium
    }

    Sidebar.Wrapper {
        id: sidebar

        screenState: root.screenState

        anchors.top: notifications.bottom
        anchors.bottom: utilities.top
        anchors.right: parent.right
        anchors.topMargin: -notifications.anchors.topMargin
    }
}
