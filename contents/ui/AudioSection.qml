pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PC3

ColumnLayout {
    id: root
    required property string title
    required property string kind
    property var devices: []
    property var currentDevice: null
    property bool busy: false
    signal action(string action, string kind, string name, var value)
    spacing: Kirigami.Units.smallSpacing

    RowLayout {
        Layout.fillWidth: true
        PC3.Label {
            text: root.title
            font.bold: true
            Layout.fillWidth: true
        }
        PC3.Label {
            text: root.currentDevice ? Math.round(volume.pressed ? volume.value : root.currentDevice.volume) + "%" : "—"
        }
        PC3.ToolButton {
            enabled: !!root.currentDevice && !root.busy
            icon.name: root.kind === "input"
                ? (root.currentDevice && root.currentDevice.muted ? "microphone-sensitivity-muted" : "microphone-sensitivity-high")
                : (root.currentDevice && root.currentDevice.muted ? "audio-volume-muted" : "audio-volume-high")
            Accessible.name: (root.currentDevice && root.currentDevice.muted ? "Unmute " : "Mute ") + root.title.toLowerCase()
            onClicked: root.action("mute", root.kind, root.currentDevice.name, "toggle")
            PC3.ToolTip { text: parent.Accessible.name }
        }
    }
    PC3.Slider {
        id: volume
        property real requestedVolume: 0
        property string dragDevice: ""
        Layout.fillWidth: true
        enabled: !!root.currentDevice && !root.busy
        from: 0
        to: 100
        stepSize: 1
        Accessible.name: root.kind === "input" ? "Microphone volume" : "Output volume"
        // Apply once on release; keyboard changes apply immediately.
        onPressedChanged: {
            if (pressed) {
                requestedVolume = value;
                dragDevice = root.currentDevice ? root.currentDevice.name : "";
            } else if (dragDevice) {
                root.action("volume", root.kind, dragDevice, Math.round(requestedVolume));
                dragDevice = "";
            }
        }
        onMoved: {
            requestedVolume = value;
            if (!pressed && root.currentDevice) root.action("volume", root.kind, root.currentDevice.name, Math.round(value));
        }
        Binding {
            target: volume
            property: "value"
            value: root.currentDevice ? Math.min(100, root.currentDevice.volume) : 0
            when: !volume.pressed
        }
    }
    Repeater {
        model: root.devices
        RowLayout {
            required property var modelData
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing

            PC3.ItemDelegate {
                id: deviceButton
                Layout.fillWidth: true
                enabled: !root.busy
                highlighted: modelData.default
                text: modelData.description
                icon.name: root.kind === "input" ? "audio-input-microphone" : "audio-speakers"
                Accessible.name: text + (modelData.default ? ", selected" : "")
                onClicked: root.action("select", root.kind, modelData.name, undefined)
                PC3.ToolTip { text: deviceButton.text }
	    }

	    PC3.Switch {
                visible: root.kind === "input"
                enabled: !root.busy
                checked: modelData.monitorMode === "stereo"
                text: "Mono / Stereo"
                Accessible.name: (checked ? "Switch to mono" : "Switch to stereo") + " monitor for " + modelData.description
                onToggled: root.action(
                    "monitor_mode",
                    "input",
                    modelData.name,
                    checked ? "stereo" : "mono"
                )
                PC3.ToolTip { text: parent.checked ? "Monitor: Stereo" : "Monitor: Mono" }
            }

            PC3.ToolButton {
                visible: root.kind === "input"
                enabled: !root.busy
                checkable: true
                checked: !!modelData.monitoring
                icon.name: "audio-headphones"
                Accessible.name: (modelData.monitoring ? "Disable" : "Enable") + " monitor for " + modelData.description
                onClicked: root.action("monitor", "input", modelData.name, modelData.monitoring ? "0" : "1")
                PC3.ToolTip { text: modelData.monitoring ? "Monitor: ON" : "Monitor: OFF" }
            }
        }
    }
    PC3.Label {
        visible: root.devices.length === 0
        text: root.kind === "input" ? "No microphones connected" : "No outputs connected"
        color: Kirigami.Theme.disabledTextColor
    }
}
