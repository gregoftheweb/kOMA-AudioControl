import QtQuick
import QtQuick.Window
import org.kde.kirigami as Kirigami
import "../contents/ui"

Window {
    id: window
    width: 440
    height: 570
    visible: true
    color: "#151b25"
    AudioPopup {
        anchors.fill: parent
        // Standalone preview lacks plasmashell's injected palette.
        Kirigami.Theme.inherit: false
        Kirigami.Theme.textColor: "#E9EEF5"
        Kirigami.Theme.backgroundColor: "#151B25"
        Kirigami.Theme.highlightColor: "#23C8FF"
        Kirigami.Theme.highlightedTextColor: "#0A0D12"
        Kirigami.Theme.disabledTextColor: "#8692A3"
        audioState: ({
            outputs: [
                {name: "analog", description: "Built-in Audio Analog Stereo", volume: 65, muted: false, default: false},
                {name: "usb", description: "USB Audio Device Digital Stereo", volume: 80, muted: false, default: true}
            ],
            inputs: [
                {name: "mic", description: "Built-in Microphone", volume: 70, muted: false, default: false},
                {name: "webcam", description: "USB Live Camera", volume: 90, muted: false, default: false},
                {name: "italk", description: "iTalk-02 Mono", volume: 94, muted: false, default: true}
            ],
            output: {name: "usb", description: "USB Audio Device Digital Stereo", volume: 80, muted: false},
            input: {name: "italk", description: "iTalk-02 Mono", volume: 94, muted: false}
        })
        onAction: function(action, kind, name, value) { console.log(action, kind, name, value); }
    }
    Timer {
        interval: 1500
        running: Qt.application.arguments.indexOf("--capture") !== -1
        onTriggered: window.contentItem.grabToImage(function(result) {
            result.saveToFile("/tmp/koma-audio-preview.png");
            Qt.quit();
        })
    }
}
