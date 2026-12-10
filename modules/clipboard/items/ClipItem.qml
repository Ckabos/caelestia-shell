pragma ComponentBehavior: Bound

import QtQuick
import Caelestia.Config
import qs.components
import qs.services

Item {
    id: root

    required property var modelData   // { id, preview, isImage }

    signal activated
    signal pinRequested
    signal deleteRequested

    implicitHeight: Tokens.sizes.launcher.itemHeight

    anchors.left: parent?.left
    anchors.right: parent?.right

    StateLayer {
        radius: Tokens.rounding.large
        onClicked: root.activated()
    }

    Item {
        anchors.fill: parent
        anchors.leftMargin: Tokens.padding.medium
        anchors.rightMargin: Tokens.padding.medium
        anchors.margins: Tokens.padding.small

        MaterialIcon {
            id: kindIcon

            text: root.modelData?.isImage ? "image" : "content_paste"
            anchors.verticalCenter: parent.verticalCenter
        }

        StyledText {
            id: preview

            anchors.left: kindIcon.right
            anchors.leftMargin: Tokens.spacing.medium
            anchors.right: actions.left
            anchors.rightMargin: Tokens.spacing.small
            anchors.verticalCenter: parent.verticalCenter

            // La preview ya viene cortada por el servicio; elide es solo para
            // que no desborde la fila.
            text: root.modelData?.preview ?? ""
            elide: Text.ElideRight
            maximumLineCount: 1
        }

        Row {
            id: actions

            spacing: Tokens.spacing.small
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter

            MaterialIcon {
                text: "push_pin"
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.pinRequested()
                }
            }

            MaterialIcon {
                text: "delete"
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.deleteRequested()
                }
            }
        }
    }
}
