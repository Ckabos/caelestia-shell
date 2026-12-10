pragma ComponentBehavior: Bound

import QtQuick
import Caelestia.Config
import qs.components
import qs.services

Item {
    id: root

    required property var modelData   // { name, tpl }

    signal activated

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
            id: icon

            text: "terminal"
            anchors.verticalCenter: parent.verticalCenter
        }

        Column {
            anchors.left: icon.right
            anchors.leftMargin: Tokens.spacing.medium
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter

            StyledText {
                text: root.modelData?.name ?? ""
                elide: Text.ElideRight
                width: parent.width
            }

            // El payload ya renderizado con LHOST/LPORT reales: así se ve
            // exactamente lo que va a ir al portapapeles antes de copiarlo.
            StyledText {
                text: RevShells.render(root.modelData?.tpl ?? "")
                elide: Text.ElideRight
                maximumLineCount: 1
                width: parent.width
                color: Colours.palette.m3outline
            }
        }
    }
}
