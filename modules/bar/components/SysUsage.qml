pragma ComponentBehavior: Bound

import QtQuick
import Caelestia.Config
import Caelestia.Services
import qs.components
import qs.services

// CPU y memoria en la barra.
//
// Los servicios del plugin sólo sondean mientras algo los referencia, de ahí
// los ServiceRef: sin ellos las lecturas se quedan en 0 para siempre.
// Un clic abre el dashboard, que es donde está el detalle.
Item {
    id: root

    required property ScreenState screenState

    // Avisar en color cuando aprieta, que es cuando interesa mirar.
    readonly property bool cpuHot: Cpu.percentage >= 80
    readonly property bool memHot: Memory.total > 0 && (Memory.used / Memory.total) >= 0.85

    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    ServiceRef {
        service: Cpu
    }

    ServiceRef {
        service: Memory
    }

    Row {
        id: row

        anchors.centerIn: parent
        spacing: Tokens.spacing.medium

        Row {
            spacing: Tokens.spacing.extraSmall

            MaterialIcon {
                anchors.verticalCenter: parent.verticalCenter
                text: "memory"
                color: root.cpuHot ? Colours.palette.m3error : Colours.palette.m3onSurface
            }

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                text: `${Math.round(Cpu.percentage)}%`
                color: root.cpuHot ? Colours.palette.m3error : Colours.palette.m3onSurface
            }
        }

        Row {
            spacing: Tokens.spacing.extraSmall

            MaterialIcon {
                anchors.verticalCenter: parent.verticalCenter
                text: "developer_board"
                color: root.memHot ? Colours.palette.m3error : Colours.palette.m3onSurface
            }

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                text: Memory.total > 0 ? `${Math.round(Memory.used / Memory.total * 100)}%` : "—"
                color: root.memHot ? Colours.palette.m3error : Colours.palette.m3onSurface
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.screenState.dashboard = !root.screenState.dashboard
    }
}
