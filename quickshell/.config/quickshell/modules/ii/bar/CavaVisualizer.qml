import qs.modules.common
import qs.modules.common.functions
import qs.services
import QtQuick
import Quickshell.Io
import Quickshell.Services.Pipewire

Item {
    id: root
    property int barCount: 22
    property real barWidth: 3
    property real barSpacing: 4
    property real maxBarHeight: 18
    property list<real> values: []
    // An app recording the mic means a call/meeting, whose audio has no MPRIS player
    readonly property bool inCall: Pipewire.linkGroups.values.some(link => link.source?.type === PwNodeType.AudioSource && link.target?.type === PwNodeType.AudioInStream)
    readonly property bool active: (MprisController.activePlayer?.isPlaying ?? false) || inCall

    implicitWidth: barCount * barWidth + (barCount - 1) * barSpacing
    implicitHeight: Appearance.sizes.baseBarHeight

    Process {
        id: cavaProc
        running: root.active
        onRunningChanged: {
            if (!running)
                root.values = [];
        }
        command: ["cava", "-p", `${FileUtils.trimFileProtocol(Directories.scriptPath)}/cava/bar_config.txt`]
        stdout: SplitParser {
            onRead: data => {
                root.values = data.split(";").map(p => parseFloat(p.trim())).filter(p => !isNaN(p));
            }
        }
    }

    Row {
        anchors.centerIn: parent
        spacing: root.barSpacing

        Repeater {
            model: root.barCount

            Rectangle {
                required property int index
                readonly property real level: (root.values[index] ?? 0) / 100
                anchors.verticalCenter: parent.verticalCenter
                implicitWidth: root.barWidth
                implicitHeight: Math.max(root.barWidth, level * root.maxBarHeight)
                radius: root.barWidth / 2
                color: Appearance.colors.colOnLayer0
                opacity: 0.55 + level * 0.45

                Behavior on implicitHeight {
                    NumberAnimation { duration: 60 }
                }
            }
        }
    }
}
