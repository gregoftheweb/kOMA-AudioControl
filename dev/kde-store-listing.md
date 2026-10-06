# KDE Store submission — kOMA Audio Control 0.1.0

Name: kOMA Audio Control
Category: Plasma 6 Applets
Version: 0.1.0
License: MIT
Tags: koma, plasma6, kde, audio, volume, microphone, pipewire, pulseaudio, widget
Homepage: https://github.com/gregoftheweb/kOMA-AudioControl
Download file: com.columbiafoundry.komaaudiocontrol-0.1.0.plasmoid
Screenshots: screenshots/audio-control-popup.png and screenshots/audio-control-panel.png

## Short description
Output and microphone volume, mute, and device selection in a compact KDE Plasma 6 panel widget.

## Description
kOMA Audio Control puts output and microphone controls together in a compact popup. Its layout is inspired by Omarchy's audio panel, while its controls, colors, fonts, and popup surface follow your Plasma theme.

Features:
- Separate output and microphone sections, each with volume and mute controls.
- Choose the default output or input device, with the selected device highlighted.
- Device lists refresh while open and follow external changes and hotplug events.
- Switching devices moves running streams that use the previous default; streams routed elsewhere stay in place. A warning appears if a stream cannot be moved.
- Middle-click the panel icon to toggle output mute.
- Volume sliders support keyboard control. Mouse changes apply on release, and changing volume does not automatically unmute.
- No audio recording, microphone level sampling, or network access.

Requirements: KDE Plasma 6, Python 3, pactl, and a running PipeWire PulseAudio-compatible service or PulseAudio. On Arch/EndeavourOS, pactl is supplied by libpulse. The widget uses Plasma's executable data engine.

Install the plasmoid through Plasma's widget installer and add kOMA Audio Control to your panel. Installation does not change existing volume, mute, or device routing settings. No administrator access or separate helper installation is required for the widget itself.

Status refreshes every 10 seconds while closed and every 1.5 seconds while open, plus after changes. The widget does not create a persistent helper service.

## Changelog
Initial release: output and microphone volume, independent mute controls, default device selection, selective stream migration, panel middle-click mute, and native Plasma appearance.
