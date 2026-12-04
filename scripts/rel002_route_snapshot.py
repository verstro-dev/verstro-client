"""Pure forwarding-path check for bounded REL-002 macOS observations; no I/O.

Darwin may refine a prefix match into a host route during traffic. Compare the
resolved next hop and interface, while rejecting missing or unusable results.
"""
import ipaddress
import re


def forwarding_path(text: str, destination: str) -> dict[str, str]:
    rows = re.findall(r'^\s*(destination|gateway|interface|mask|flags):\s*(.*?)\s*$', text, re.M)
    values = {}
    for key, value in rows:
        if key in values:
            raise ValueError('duplicate_route_field')
        values[key] = value
    if not {'destination', 'gateway', 'interface', 'flags'} <= values.keys():
        raise ValueError('incomplete_route')
    flags = values['flags']
    if not re.fullmatch(r'<[A-Z0-9_,]+>', flags):
        raise ValueError('invalid_route_flags')
    flags = set(flags[1:-1].split(','))
    if not {'UP', 'GATEWAY'} <= flags or {'REJECT', 'BLACKHOLE'} & flags:
        raise ValueError('unusable_route')
    gateway = str(ipaddress.IPv4Address(values['gateway']))
    interface = values['interface']
    if not re.fullmatch(r'[A-Za-z][A-Za-z0-9_.:-]{0,63}', interface):
        raise ValueError('invalid_route_interface')
    if destination == 'default':
        if values['destination'] != 'default' or values.get('mask') != 'default' or 'HOST' in flags:
            raise ValueError('invalid_default_route')
    else:
        target = ipaddress.IPv4Address(destination)
        matched = values['destination']
        mask = values.get('mask')
        if matched == 'default':
            if mask != 'default' or 'HOST' in flags:
                raise ValueError('invalid_default_match')
        elif mask is None:
            if 'HOST' not in flags or ipaddress.IPv4Address(matched) != target:
                raise ValueError('unproven_host_route')
        else:
            network = ipaddress.IPv4Network(f'{matched}/{mask}', strict=True)
            if target not in network:
                raise ValueError('route_does_not_cover_target')
            if ('HOST' in flags) != (network.prefixlen == 32):
                raise ValueError('inconsistent_host_route')
    return {'query': destination, 'gateway': gateway, 'interface': interface}
