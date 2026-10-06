import importlib.machinery
import importlib.util
from pathlib import Path
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
loader = importlib.machinery.SourceFileLoader('audio', str(ROOT / 'contents/code/komaaudiocontrol'))
spec = importlib.util.spec_from_loader(loader.name, loader)
audio = importlib.util.module_from_spec(spec)
loader.exec_module(audio)


def state():
    old = {'index': 1, 'name': 'old', 'default': True}
    new = {'index': 2, 'name': 'new', 'default': False}
    return {'outputs': [old, new], 'inputs': [old, new], 'output': old, 'input': old}


class AudioTests(unittest.TestCase):
    def test_filter_monitor_sources(self):
        self.assertTrue(audio.is_monitor({'name': 'speaker.monitor'}))
        self.assertTrue(audio.is_monitor({'properties': {'device.class': 'monitor'}}))
        self.assertTrue(audio.is_monitor({'monitor_of_sink': 0}))
        self.assertFalse(audio.is_monitor({'name': 'mic', 'monitor_of_sink': 4294967295}))

    def test_normalize_stereo_volume(self):
        result = audio.normalize({'index': 8, 'name': 'usb', 'mute': True,
                                  'volume': {'left': {'value': 32768}, 'right': {'value': 65536}}}, 'usb')
        self.assertEqual(result['volume'], 75)
        self.assertTrue(result['default'])
        self.assertTrue(result['muted'])

    def test_unplugged_device_does_not_issue_commands(self):
        with patch.object(audio, 'status', return_value=state()), patch.object(audio, 'pactl') as call:
            with self.assertRaisesRegex(RuntimeError, 'disconnected'):
                audio.act('volume', 'output', 'missing', 50)
            call.assert_not_called()

    def test_out_of_range_volume_rejected(self):
        for volume in (-1, 101):
            with self.subTest(volume=volume), patch.object(audio, 'status', return_value=state()), patch.object(audio, 'pactl') as call:
                with self.assertRaises(ValueError):
                    audio.act('volume', 'output', 'old', volume)
                call.assert_not_called()

    def test_volume_does_not_unmute(self):
        with patch.object(audio, 'status', return_value=state()), patch.object(audio, 'pactl') as call:
            audio.act('volume', 'input', 'old', 37)
            call.assert_called_once_with('set-source-volume', '1', '37%')

    def test_mute_targets_output(self):
        with patch.object(audio, 'status', return_value=state()), patch.object(audio, 'pactl') as call:
            audio.act('mute', 'output', 'old', 'toggle')
            call.assert_called_once_with('set-sink-mute', '1', 'toggle')

    def test_switch_moves_only_previous_default_streams(self):
        for kind, endpoint, stream in [('output', 'sink', 'sink-input'), ('input', 'source', 'source-output')]:
            with self.subTest(kind=kind), patch.object(audio, 'status', return_value=state()), patch.object(audio, 'pactl') as call:
                call.side_effect = ['', [{'index': 4, endpoint: 1}, {'index': 5, endpoint: 9}], '']
                audio.act('select', kind, 'new')
                self.assertEqual(call.call_args_list[0].args, ('set-default-' + endpoint, 'new'))
                self.assertEqual(call.call_args_list[-1].args, ('move-' + stream, '4', '2'))
                self.assertEqual(call.call_count, 3)

    def test_failed_move_reports_partial_success(self):
        with patch.object(audio, 'status', return_value=state()), patch.object(audio, 'pactl') as call:
            call.side_effect = ['', [{'index': 4, 'sink': 1}], RuntimeError('stream disappeared')]
            result = audio.act('select', 'output', 'new')
            self.assertIn('could not be moved', result['warning'])

    def test_select_existing_default_does_not_move_streams(self):
        with patch.object(audio, 'status', return_value=state()), patch.object(audio, 'pactl') as call:
            audio.act('select', 'output', 'old')
            call.assert_called_once_with('set-default-sink', 'old')


if __name__ == '__main__':
    unittest.main()
