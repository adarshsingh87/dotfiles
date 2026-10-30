import qs
import qs.modules.common
import qs.modules.common.widgets
import QtQuick

MouseArea {
    id: root
    implicitWidth: 32
    implicitHeight: 32
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor

    onClicked: GlobalStates.sessionOpen = !GlobalStates.sessionOpen

    MaterialCookie {
        anchors.fill: parent
        implicitSize: root.implicitWidth
        sides: 9
        color: root.containsMouse ? Appearance.colors.colPrimaryHover : Appearance.colors.colPrimary
        rotation: root.containsMouse ? 40 : 0
        Behavior on rotation {
            animation: Appearance.animation.elementMove.numberAnimation.createObject(this)
        }
    }

    MaterialSymbol {
        anchors.centerIn: parent
        text: "power_settings_new"
        iconSize: Appearance.font.pixelSize.larger
        color: Appearance.colors.colOnPrimary
    }
}
