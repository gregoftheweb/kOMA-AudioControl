pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PC3
import org.kde.plasma.plasma5support as P5Support

PlasmoidItem {
    id: root
    property var audioState: ({ outputs: [], inputs: [], output: null, input: null })
    property bool busy: false
    property bool refreshing: false
    property string message: ""
    property int generation: 0
    property int refreshGeneration: 0
    readonly property string helper: decodeURIComponent(Qt.resolvedUrl("../code/komaaudiocontrol").toString().replace("file://", ""))
    readonly property var output: audioState.output
    readonly property string volumeIcon: !output || output.muted ? "audio-volume-muted"
        : output.volume > 65 ? "audio-volume-high" : output.volume > 30 ? "audio-volume-medium" : "audio-volume-low"
    Plasmoid.icon: volumeIcon
    toolTipMainText: "kOMA Audio Control"
    toolTipSubText: output ? output.description + " · " + (output.muted ? "Muted" : output.volume + "%") : "No output device"
    preferredRepresentation: compactRepresentation

    function quote(value) { return "'" + String(value).replace(/'/g, "'\\''") + "'"; }
    function command(args) { return "python3 " + quote(helper) + " " + args.map(quote).join(" "); }
    function refresh() {
        if (busy || refreshing) return;
        refreshing = true;
        refreshGeneration = generation;
        reader.connectSource(command(["status"]));
    }
    function act(action, kind, name, value) {
        if (busy || !name) return;
        generation++;
        busy = true;
        message = "";
        var args = [action, kind, name];
        if (value !== undefined) args.push(String(value));
        writer.connectSource(command(args));
    }

    P5Support.DataSource {
        id: reader
        engine: "executable"
        connectedSources: []
        onNewData: function(source, data) {
            disconnectSource(source);
            root.refreshing = false;
            if (root.refreshGeneration !== root.generation) return;
            if (data["exit code"] !== 0) {
                root.message = String(data.stderr || "Audio server unavailable.").trim();
                return;
            }
            try { root.audioState = JSON.parse(data.stdout); }
            catch (error) { root.message = "Could not read audio devices."; }
        }
    }
    P5Support.DataSource {
        id: writer
        engine: "executable"
        connectedSources: []
        onNewData: function(source, data) {
            disconnectSource(source);
            root.busy = false;
            if (data["exit code"] !== 0) {
                root.message = String(data.stderr || "Audio change failed.").trim();
                root.refresh();
                return;
            }
            try {
                root.audioState = JSON.parse(data.stdout);
                root.message = root.audioState.warning || "";
            } catch (error) { root.message = "Could not read updated audio state."; }
        }
    }
    Timer {
        interval: root.expanded ? 1500 : 10000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.refresh()
    }
    onExpandedChanged: { if (root.expanded) root.refresh(); }

    compactRepresentation: PC3.ToolButton {
        Layout.minimumWidth: 24
        Layout.minimumHeight: 24
        icon.name: root.volumeIcon
        Accessible.name: "kOMA Audio Control"
        onClicked: root.expanded = !root.expanded
        TapHandler {
            acceptedButtons: Qt.MiddleButton
            onTapped: { if (root.output) root.act("mute", "output", root.output.name, "toggle"); }
        }
    }
    fullRepresentation: AudioPopup {
        audioState: root.audioState
        busy: root.busy
        message: root.message
        onAction: function(action, kind, name, value) { root.act(action, kind, name, value); }
        onRefreshRequested: root.refresh()
    }
}
