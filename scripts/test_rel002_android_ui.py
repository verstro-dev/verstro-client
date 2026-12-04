import copy
from pathlib import Path
import unittest
import xml.etree.ElementTree as ET

from rel002_android_ui import mode_control, mode_snapshot

FIXTURES = Path(__file__).parent / 'testdata'


def fixture(mode):
    return ET.parse(FIXTURES / ('rel002_android_mode_' + mode + '.xml')).getroot()


class ModeEvidenceTests(unittest.TestCase):
    def test_real_c13_label_false_does_not_hide_checked_child(self):
        root = fixture('rule')
        self.assertTrue(all(n.get('checked') == 'false' for n in root))
        self.assertEqual(mode_snapshot(root), {
            'mode': 'rule', 'smart_radio_checked': 'true',
            'global_radio_checked': 'false',
        })

    def test_real_saved_global_and_restore_use_same_parser_and_radio_target(self):
        for mode in ['global', 'rule']:
            root = fixture(mode)
            self.assertEqual(mode_snapshot(root)['mode'], mode)
            radio = mode_control(root, mode)
            self.assertEqual(radio.get('class'), 'android.widget.RadioButton')
            self.assertEqual(radio.get('checked'), 'true')

    def test_duplicate_or_missing_label_or_radio_is_rejected(self):
        for kind in ['label', 'radio', 'missing-label', 'missing-radio', 'extra-radio']:
            root = fixture('rule')
            if kind == 'label': root.append(copy.deepcopy(root[0]))
            elif kind == 'radio': root[0].append(copy.deepcopy(mode_control(root, 'rule')))
            elif kind == 'missing-label': root.remove(root[0])
            elif kind == 'missing-radio': root[0].clear()
            else: root.append(copy.deepcopy(mode_control(root, 'rule')))
            with self.subTest(kind=kind), self.assertRaises(ValueError): mode_snapshot(root)

    def test_neither_or_both_checked_or_unknown_checked_is_rejected(self):
        for value in ['true', 'false', 'unknown', None]:
            root = fixture('rule')
            for radio in root.iter('node'):
                if radio.get('class') == 'android.widget.RadioButton':
                    if value is None: radio.attrib.pop('checked')
                    else: radio.set('checked', value)
            with self.subTest(value=value), self.assertRaises(ValueError): mode_snapshot(root)

    def test_wrong_package_container_or_radio_never_yields_coordinates(self):
        for who, key, value in [('label', 'package', 'com.verstro.app'),
                                ('label', 'class', 'other'),
                                ('radio', 'package', 'com.follow.clash'),
                                ('radio', 'enabled', 'false'),
                                ('radio', 'clickable', 'false'),
                                ('radio', 'checkable', 'false')]:
            root = fixture('rule')
            node = root[0] if who == 'label' else mode_control(root, 'rule')
            node.set(key, value)
            with self.subTest(who=who, key=key), self.assertRaises(ValueError): mode_control(root, 'global')

    def test_unknown_target_or_unbounded_radio_is_rejected(self):
        with self.assertRaises(ValueError): mode_control(fixture('rule'), 'direct')
        for bounds in ['bad', '[0,0][0,0]', '[0,0][9000,9000]']:
            root = fixture('rule');mode_control(root, 'rule').set('bounds', bounds)
            with self.subTest(bounds=bounds), self.assertRaises(ValueError): mode_snapshot(root)


if __name__ == '__main__': unittest.main()
