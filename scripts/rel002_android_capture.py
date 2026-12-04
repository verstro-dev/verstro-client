"""Local REL-002 evidence helpers; importing never reads a device or opens a URL.

The supplied read callback must enforce its passed timeout, including child
cleanup. The caller retains its existing whole-step guard and scope checkpoint.
PNG validation covers the byte limit/signature; selection still needs live pixels.
"""
import hashlib
import ipaddress
import math
from pathlib import Path
import re
import time


PNG_LIMIT = 1048576
WINDOW_SECONDS = 10.0
MIN_READ_SECONDS = 4.0  # One second work plus the existing three-second reap reserve.
# Pinned same-instance supplier evidence: DO Droplet 573148668, plan §239.
# These are exact addresses, never a geography/ASN/prefix allow rule.
SG_EXIT_IPS = frozenset(('168.144.45.134', '2400:6180:0:d2:0:2:e4f9:7000'))
TLS_VERSIONS = ('TLSv1.2', 'TLSv1.3')


def classify_trace(root, *, expected_url, navigation_wall, observed_wall):
    """Classify supplied Chrome evidence; never navigate or accept a new egress.

    A reported HTTPS response and canonical node ownership are separate facts.
    This observation does not replace the caller's PNG/tail-URL acceptance.
    Only the two pinned SG addresses can enter the verified observation branch.
    Existing closed executions retain their original scope and verdicts.
    """
    if (not isinstance(expected_url, str) or re.fullmatch(
            r'https://www\.cloudflare\.com/cdn-cgi/trace\?'
            r'verstro_c[1-9][0-9]{0,3}=[0-9a-f]{8}-sg-reality', expected_url) is None):
        raise ValueError('trace target outside fixed scope')
    for value in (navigation_wall, observed_wall):
        if type(value) not in (int, float) or not math.isfinite(value) or value <= 0:
            raise ValueError('trace wall clock unavailable')
    if observed_wall < navigation_wall:
        raise ValueError('trace wall clock reversed')

    nodes = list(root.iter('node'))
    if len(nodes) > 4096 or sum(len(n.get('text', '')) for n in nodes) > 262144:
        raise ValueError('trace UI size')
    chrome = [n for n in nodes if n.get('package') == 'com.android.chrome']
    bars = [n.get('text', '') for n in chrome
            if n.get('resource-id') == 'com.android.chrome:id/url_bar']
    if len(bars) != 1:
        raise ValueError('Chrome URL missing or ambiguous')
    display = bars[0]
    if display.startswith('http://'):
        raise ValueError('insecure trace URL')
    if (display.removeprefix('https://').removeprefix('www.')
            != expected_url.removeprefix('https://www.')):
        raise ValueError('wrong or stale trace URL')

    unavailable = {'result': 'loading_or_unavailable', 'exit_verified': False,
                   'TLS_verified': False}
    text = '\n'.join(n.get('text', '') for n in chrome)
    errors = sorted(set(re.findall(r'\bERR_[A-Z_]+\b', text)))
    if errors:
        return dict(unavailable, result='failed', errors=errors)

    required = {'h', 'ip', 'ts', 'tls', 'visit_scheme', 'http'}
    bodies = []
    counts = dict.fromkeys(required, 0)
    for node in chrome:
        fields = {}
        for line in node.get('text', '').splitlines():
            key, separator, value = line.partition('=')
            if separator and key in required:
                counts[key] += 1
                fields[key] = value
        if required <= fields.keys():
            bodies.append(fields)
    if any(count > 1 for count in counts.values()):
        raise ValueError('ambiguous trace fields')
    if len(bodies) != 1:
        return unavailable
    fields = bodies[0]
    ip = fields['ip']
    if '%' in ip:
        raise ValueError('scoped trace address')
    try:
        address = ipaddress.ip_address(ip)
    except ValueError:
        raise ValueError('invalid trace address') from None
    if re.fullmatch(r'[0-9]{1,16}(?:\.[0-9]{1,6})?', fields['ts']) is None:
        raise ValueError('invalid response timestamp')
    response_wall = float(fields['ts'])
    if (fields['h'] != 'www.cloudflare.com' or fields['visit_scheme'] != 'https'
            or fields['tls'] not in TLS_VERSIONS
            or fields['http'] not in ('http/1.0', 'http/1.1', 'http/2', 'http/3')
            or not navigation_wall - 5 <= response_wall <= observed_wall + 5):
        return dict(unavailable, reason='unverified_response_fields')
    if str(address) in SG_EXIT_IPS:
        return {'result': 'exit_tls_verified', 'exit_verified': True,
                'TLS_verified': True, 'exit_ip': str(address), 'tls': fields['tls']}
    return {'result': 'https_egress_unverified', 'exit_verified': False,
            'TLS_verified': False, 'https_response_observed': True,
            'ip_version': address.version,
            'observed_ip_sha256': hashlib.sha256(ip.encode()).hexdigest(),
            'tls': fields['tls']}


def assess_native_trace_bookends(before, after, *, expected_url, navigation_wall,
                                before_wall, after_wall, elapsed_seconds,
                                capture_started_wall):
    """Assess two saved native responses without claiming visual or scope pass.

    The caller binds these inputs to its fixed URL, original clocks and receipts.
    Complete native body evidence remains usable behind a browser UI overlay.
    The two snapshots prove bounded observations, never a continuous transaction
    or protocol/throughput/Flex acceptance. No reads or device actions occur here.
    """
    for value in (navigation_wall, before_wall, after_wall, elapsed_seconds,
                  capture_started_wall):
        if type(value) not in (int, float) or not math.isfinite(value):
            raise ValueError('native evidence clock unavailable')
    if (not 0 <= elapsed_seconds < WINDOW_SECONDS
            or not 0 < capture_started_wall <= navigation_wall <= before_wall <= after_wall
            or after_wall - before_wall > elapsed_seconds + 2
            or after_wall - capture_started_wall >= 540):
        raise ValueError('native evidence interval outside original bounds')
    first = classify_trace(before, expected_url=expected_url,
                           navigation_wall=navigation_wall, observed_wall=before_wall)
    last = classify_trace(after, expected_url=expected_url,
                          navigation_wall=navigation_wall, observed_wall=after_wall)
    unavailable = {'result': 'native_unverified', 'exit_verified': False,
                   'TLS_verified': False, 'full_acceptance': False,
                   'visual_acceptance': 'not_evaluated'}
    if (first['result'] != 'exit_tls_verified'
            or last['result'] != 'exit_tls_verified'
            or (first['exit_ip'], first['tls']) != (last['exit_ip'], last['tls'])):
        return unavailable
    # Deliberately distinct from the old observer/ledger's visual success enum.
    return {'result': 'native_exit_tls_evidence', 'exit_verified': True,
            'TLS_verified': True, 'exit_ip': first['exit_ip'], 'tls': first['tls'],
            'full_acceptance': False, 'visual_acceptance': 'not_evaluated',
            'elapsed_seconds': elapsed_seconds}


def read_png(path):
    with Path(path).open('rb') as stream:
        data = stream.read(PNG_LIMIT + 1)
    if len(data) > PNG_LIMIT or not data.startswith(b'\x89PNG\r\n\x1a\n'):
        raise ValueError('PNG signature or size')
    return data


def observe_trace(read, *, checkpoint, clock=time.monotonic, wait=time.sleep):
    last = None
    def now():
        nonlocal last
        value = clock()
        if (type(value) not in (int, float) or not math.isfinite(value)
                or (last is not None and value < last)):
            raise ValueError('observation clock discontinuity')
        last = value
        return value

    start = now()
    deadline = start + WINDOW_SECONDS
    reads = 0
    unavailable = {'result': 'loading_or_unavailable', 'exit_verified': False,
                   'TLS_verified': False}
    def finish(observation, reason):
        ended = now()
        if ended >= deadline:
            observation, reason = unavailable, 'observation_deadline'
        return {'observation': observation, 'observations': reads,
                'elapsed_seconds': ended - start, 'reason': reason}

    while reads < 2:
        checkpoint()
        left = deadline - now()
        if left < MIN_READ_SECONDS:
            return finish(unavailable, 'observation_deadline')
        reads += 1
        observation = read(left)
        checkpoint()
        if now() >= deadline:
            return finish(unavailable, 'observation_deadline')
        if (not isinstance(observation, dict)
                or observation.get('result') not in
                ('loading_or_unavailable', 'failed', 'https_egress_unverified',
                 'exit_tls_verified')):
            raise ValueError('unknown trace observation')
        if observation['result'] == 'exit_tls_verified':
            if (observation.get('exit_verified') is not True
                    or observation.get('TLS_verified') is not True
                    or observation.get('exit_ip') not in SG_EXIT_IPS
                    or observation.get('tls') not in TLS_VERSIONS):
                raise ValueError('inconsistent SG trace success')
        if observation['result'] == 'https_egress_unverified':
            if (observation.get('exit_verified') is not False
                    or observation.get('TLS_verified') is not False
                    or observation.get('https_response_observed') is not True
                    or type(observation.get('ip_version')) is not int
                    or observation['ip_version'] not in (4, 6)
                    or not isinstance(observation.get('observed_ip_sha256'), str)
                    or re.fullmatch(r'[0-9a-f]{64}', observation['observed_ip_sha256']) is None
                    or observation.get('tls') not in TLS_VERSIONS
                    or set(observation) != {'result', 'exit_verified', 'TLS_verified',
                                             'https_response_observed', 'ip_version',
                                             'observed_ip_sha256', 'tls'}):
                raise ValueError('inconsistent unverified HTTPS observation')
        if observation['result'] != 'loading_or_unavailable':
            return finish(observation, 'settled')
        if reads == 2:
            return finish(observation, 'observation_limit')
        if deadline - now() < MIN_READ_SECONDS + 1:
            return finish(unavailable, 'observation_deadline')
        checkpoint()
        wait(1.0)
        checkpoint()
    raise AssertionError('unreachable observation count')
