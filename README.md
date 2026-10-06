# kOMA Audio Control

Native KDE Plasma 6 audio controls, with output and input sections arranged like
Omarchy's audio panel. Uses the active Plasma/kOMA theme's controls, fonts,
spacing, colors, and popup surface. No custom Omarchy skin.

- Output and microphone volume (0–100%) and independent mute controls.
- Device lists with the current default highlighted; hotplug and external
  changes refresh while open. Output mute switch in the header.
- Switching devices moves streams using the previous default. Streams explicitly
  routed elsewhere are left alone; failed moves show a warning.
- Middle-click the panel icon to toggle output mute. Sliders support keyboard
  control and apply mouse changes on release. Changing volume never unmutes.
- No recording, audio capture, microphone level sampling, or network access.

Requires Plasma 6, Python 3, `pactl` (Arch: `libpulse`), and a running PipeWire
PulseAudio service or PulseAudio. The UI uses Plasma's executable data engine.

```sh
bin/install             # install, link CLI, add to every panel; briefly restarts Plasma
bin/install --no-place  # install and link CLI only
komaaudiocontrol status
komaaudiocontrol volume output DEVICE_NAME 50
komaaudiocontrol mute input DEVICE_NAME toggle
komaaudiocontrol select output DEVICE_NAME
```

Device names come from `status` JSON. All commands call pactl with argument
arrays, never shell-interpolated device names. Disconnected devices are rejected.
Closed: state refresh every 10 seconds. Open: every 1.5 seconds, plus after changes.
Installation does not change existing audio routing, volume, or mute settings.

Widget ID: `com.columbiafoundry.komaaudiocontrol`. CLI: `komaaudiocontrol`.
Source: https://github.com/gregoftheweb/kOMA-AudioControl

For KDE Store installation, install the plasmoid through Plasma’s widget browser
and add it to your panel. The widget uses its bundled helper directly; the CLI
symlink and `bin/install` are only needed for command-line installation.

Checks:

```sh
python3 -m unittest discover -s tests -v
/usr/lib/qt6/bin/qmllint contents/ui/*.qml
qml6 dev/preview.qml     # fake devices, no audio changes
```

MIT © 2026 Columbia Foundry. See LICENSE.

![Audio Control popup](screenshots/audio-control-popup.png)
