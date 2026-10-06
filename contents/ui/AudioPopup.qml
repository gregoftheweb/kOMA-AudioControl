pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3
import org.kde.plasma.extras as PlasmaExtras

PlasmaExtras.Representation {
    id: root
    property var audioState: ({ outputs: [], inputs: [], output: null, input: null })
    property bool busy: false
    property string message: ""
    signal action(string action, string kind, string name, var value)
    signal refreshRequested()
    readonly property real fitHeight: Math.min(body.implicitHeight + header.implicitHeight + Kirigami.Units.largeSpacing * 3, Kirigami.Units.gridUnit * 34)
    Layout.minimumWidth: Kirigami.Units.gridUnit * 20
    Layout.preferredWidth: Kirigami.Units.gridUnit * 23
    Layout.minimumHeight: fitHeight
    Layout.preferredHeight: fitHeight
    Layout.maximumHeight: fitHeight
    collapseMarginsHint: true

    header: PlasmaExtras.PlasmoidHeading {
        RowLayout {
            anchors.fill: parent
            spacing: Kirigami.Units.smallSpacing
            Kirigami.Icon {
                source: root.audioState.output && root.audioState.output.muted ? "audio-volume-muted" : "audio-volume-high"
                Layout.preferredWidth: Kirigami.Units.iconSizes.medium
                Layout.preferredHeight: Kirigami.Units.iconSizes.medium
            }
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0
                Kirigami.Heading { text: "Audio"; level: 2 }
                PC3.Label {
                    Layout.fillWidth: true
                    text: root.audioState.output ? root.audioState.output.description : "No output device"
                    elide: Text.ElideRight
                    color: Kirigami.Theme.disabledTextColor
                }
            }
            PC3.ToolButton {
                icon.name: "view-refresh"
                Accessible.name: "Refresh audio devices"
                onClicked: root.refreshRequested()
                PC3.ToolTip { text: "Refresh audio devices" }
            }
            PC3.Switch {
                id: outputSwitch
                checked: !!root.audioState.output && !root.audioState.output.muted
                enabled: !!root.audioState.output && !root.busy
                Accessible.name: "Output audio enabled"
                onToggled: root.action("mute", "output", root.audioState.output.name, checked ? "0" : "1")
                PC3.ToolTip { text: outputSwitch.checked ? "Mute output" : "Unmute output" }
            }
        }
    }

    PC3.ScrollView {
        anchors.fill: parent
        anchors.margins: Kirigami.Units.smallSpacing
        contentWidth: availableWidth
        clip: true
        ColumnLayout {
            id: body
            width: parent.width
            spacing: Kirigami.Units.largeSpacing
            AudioSection {
                Layout.fillWidth: true
                title: "Output"
                kind: "output"
                devices: root.audioState.outputs || []
                currentDevice: root.audioState.output
                busy: root.busy
                onAction: function(action, kind, name, value) { root.action(action, kind, name, value); }
            }
            Kirigami.Separator { Layout.fillWidth: true }
            AudioSection {
                Layout.fillWidth: true
                title: "Input"
                kind: "input"
                devices: root.audioState.inputs || []
                currentDevice: root.audioState.input
                busy: root.busy
                onAction: function(action, kind, name, value) { root.action(action, kind, name, value); }
            }
            Kirigami.InlineMessage {
                visible: root.message.length > 0
                text: root.message
                Layout.fillWidth: true
                type: Kirigami.MessageType.Warning
            }
        }
    }
}
