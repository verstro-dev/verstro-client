"""Exact mode controls for the isolated REL-002 Android acceptance flow.

Flutter's labelled mode button is not checkable; its nested RadioButton owns
checked state. This module only parses supplied UI evidence and never uses adb.
"""
import re

PACKAGE = 'com.verstro.app.dev'
LABELS = {'rule': '智能分流', 'global': '全局代理'}


def _bounds(node):
    match = re.fullmatch(r'\[(\d+),(\d+)\]\[(\d+),(\d+)\]', node.get('bounds', ''))
    if not match:
        raise ValueError('mode bounds unavailable')
    left, top, right, bottom = map(int, match.groups())
    if right <= left or bottom <= top:
        raise ValueError('mode bounds empty')
    return left, top, right, bottom


def _controls(root):
    controls = {}
    for mode, label in LABELS.items():
        labels = [n for n in root.iter('node') if n.get('content-desc') == label]
        if len(labels) != 1:
            raise ValueError('mode label missing or ambiguous')
        container = labels[0]
        if (container.get('package') != PACKAGE
                or container.get('class') != 'android.widget.Button'):
            raise ValueError('mode label identity')
        radios = [n for n in container.iter('node')
                  if n.get('class') == 'android.widget.RadioButton']
        if len(radios) != 1:
            raise ValueError('mode radio missing or ambiguous')
        radio = radios[0]
        if (radio.get('package') != PACKAGE
                or any(radio.get(key) != 'true' for key in
                       ('checkable', 'enabled', 'clickable'))
                or radio.get('checked') not in ('true', 'false')):
            raise ValueError('mode radio identity or state')
        outer, inner = _bounds(container), _bounds(radio)
        if not (outer[0] <= inner[0] < inner[2] <= outer[2]
                and outer[1] <= inner[1] < inner[3] <= outer[3]):
            raise ValueError('mode radio outside its label')
        controls[mode] = radio
    if (len([n for n in root.iter('node')
             if n.get('class') == 'android.widget.RadioButton']) != 2
            or sum(n.get('checked') == 'true' for n in controls.values()) != 1):
        raise ValueError('mode selection not unique')
    return controls


def mode_snapshot(root):
    controls = _controls(root)
    return {
        'mode': next(k for k, n in controls.items() if n.get('checked') == 'true'),
        'smart_radio_checked': controls['rule'].get('checked'),
        'global_radio_checked': controls['global'].get('checked'),
    }


def mode_control(root, mode):
    if mode not in LABELS:
        raise ValueError('mode target')
    return _controls(root)[mode]
