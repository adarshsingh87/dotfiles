import qs.services
import qs.modules.common
import qs.modules.common.widgets
import QtQuick
import Quickshell.Widgets

Item {
    id: root
    // Video wallpapers can't be shown as an image, so use their thumbnail instead
    readonly property bool wallpaperIsVideo: [".mp4", ".webm", ".mkv", ".avi", ".mov"].some(ext => Config.options.background.wallpaperPath.endsWith(ext))
    readonly property string wallpaperPath: wallpaperIsVideo ? Config.options.background.thumbnailPath : Config.options.background.wallpaperPath

    implicitHeight: 130

    ClippingRectangle {
        anchors.fill: parent
        radius: Appearance.rounding.small
        color: Appearance.colors.colLayer1

        Image {
            anchors.fill: parent
            source: root.wallpaperPath
            fillMode: Image.PreserveAspectCrop
            sourceSize.width: width * 2
            asynchronous: true
            cache: false
        }
    }

    Rectangle { // Distro badge overlapping the banner's bottom-left corner
        anchors {
            left: parent.left
            bottom: parent.bottom
            leftMargin: 10
            bottomMargin: 6
        }
        implicitWidth: 38
        implicitHeight: 38
        radius: width / 2
        color: Appearance.colors.colLayer0Base

        CustomIcon {
            anchors.centerIn: parent
            width: 20
            height: 20
            source: SystemInfo.distroIcon
            colorize: true
            color: Appearance.colors.colPrimary
        }
    }
}
