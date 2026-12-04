"""Pure projections for bounded REL-002 Android observations; no device I/O.

Android service filters match the whole component (including its class name),
so a package query may return services owned by a different package.
"""
import re

SERVICE_HEADER = 'ACTIVITY MANAGER SERVICES (dumpsys activity services)'
PACKAGES = ('com.verstro.app', 'com.verstro.app.dev', 'com.follow.clash')


def service_dump_snapshot(stdout: str, stderr: str, returncode: int) -> dict:
    _successful_output(stdout, stderr, returncode)
    lines = [line.strip() for line in stdout.splitlines() if line.strip()]
    if not lines or lines[0] != SERVICE_HEADER:
        raise ValueError('missing_service_dump_header')
    records = '\n'.join(line for line in lines if line.startswith('* ServiceRecord'))
    if not records:
        if lines != [SERVICE_HEADER, '(nothing)']:
            raise ValueError('unproven_empty_service_query')
    elif '(nothing)' in lines:
        raise ValueError('conflicting_service_query')
    return {package: service_components(records, package) for package in PACKAGES}


def _successful_output(stdout: str, stderr: str, returncode: int):
    if returncode != 0 or stderr.strip() or len(stdout) > 2 * 1024 * 1024:
        raise ValueError('unknown_dump_result')
    if re.search(r'^\s*(?:Permission Denial|Error\b|Exception\b|Failure\b|Can.t\b)',
                 stdout, re.M):
        raise ValueError('dump_reported_failure')


def network_dump_snapshot(stdout: str, stderr: str, returncode: int) -> list[dict]:
    _successful_output(stdout, stderr, returncode)
    records = '\n'.join(line for line in stdout.splitlines()
                        if line.lstrip().startswith('NetworkAgentInfo{'))
    return network_snapshot(records)


def default_network_dump_snapshot(stdout: str, stderr: str, returncode: int) -> dict:
    """Report the explicit system default, not a per-UID or socket route proof.

    AOSP ConnectivityService.dump prints `Active default network:`. Missing or
    vendor-ambiguous output is unknown; connected network order is no substitute.
    """
    networks = network_dump_snapshot(stdout, stderr, returncode)
    lines = [line.strip() for line in stdout.splitlines()
             if line.strip().startswith('Active default network:')]
    if len(lines) != 1:
        raise ValueError('ambiguous_system_default')
    match = re.fullmatch(r'Active default network: ([1-9]\d*)', lines[0])
    if match is None:
        raise ValueError('missing_system_default')
    selected = [n for n in networks if n['network_id'] == int(match[1])]
    if (len(selected) != 1 or selected[0]['state'] != 'CONNECTED'
            or selected[0]['transport'] not in ('MOBILE', 'WIFI', 'ETHERNET')):
        raise ValueError('unproven_physical_default')
    return {'system_default': selected[0], 'networks': networks}


def package_dump_snapshot(stdout: str, stderr: str, returncode: int) -> dict:
    _successful_output(stdout, stderr, returncode)
    if not re.search(r'^\s*Package \[com\.verstro\.app\.dev\] \([0-9a-fA-F]+\):$',
                     stdout, re.M):
        raise ValueError('missing_test_package')
    result = {}
    for field, pattern in {
        'uid': r'^\s*userId=(\d+)\s*$',
        'version_code': r'^\s*versionCode=(\d+)\b.*$',
        'version_name': r'^\s*versionName=([0-9]+(?:\.[0-9]+)*(?:-[0-9A-Za-z]+(?:[.-][0-9A-Za-z]+)*)?)\s*$',
    }.items():
        values = re.findall(pattern, stdout, re.M)
        if len(values) != 1 or (field == 'version_name' and len(values[0]) > 64):
            raise ValueError('ambiguous_package_metadata')
        result[field] = values[0] if field == 'version_name' else int(values[0])
    return result


def service_components(text: str, package: str) -> list[str]:
    """Project records after successful dump validation; not a VPN/activity test."""
    if not re.fullmatch(r'[A-Za-z]\w*(?:\.[A-Za-z]\w*)+', package):
        raise ValueError('invalid_package_identity')
    if len(text) > 65536:
        raise ValueError('service_snapshot_size')
    result = []
    seen = set()
    for line in text.splitlines():
        if not line.strip():
            continue
        match = re.fullmatch(
            r'\s*\* ServiceRecord\{([0-9a-fA-F]+) u(\d+) '
            r'([A-Za-z]\w*(?:\.[A-Za-z]\w*)+)/([A-Za-z0-9_.$]+)\}\s*',
            line,
        )
        if match is None or match[2] != '0':
            raise ValueError('unknown_service_record')
        identity, _, owner, component = match.groups()
        if identity in seen:
            raise ValueError('duplicate_service_record')
        seen.add(identity)
        if owner == package:
            result.append(component)
    return result


def network_snapshot(text: str) -> list[dict]:
    if not text.strip() or len(text) > 65536:
        raise ValueError('missing_or_oversized_network_snapshot')
    result = []
    seen = set()
    for line in text.splitlines():
        if not line.strip():
            continue
        match = re.fullmatch(
            r'\s*NetworkAgentInfo\{network\{([1-9]\d*)\}\s+'
            r'handle\{\d+\}\s+ni\{([^}\r\n]+)\}(.*)', line,
        )
        if match is None:
            raise ValueError('unknown_network_record')
        identity, info, tail = match.groups()
        identity = int(identity)
        if identity in seen:
            raise ValueError('duplicate_network_identity')
        seen.add(identity)
        fields = re.fullmatch(
            r'(MOBILE|WIFI|VPN|ETHERNET|BLUETOOTH)(?:\[[A-Za-z0-9_+ -]*\])? '
            r'(CONNECTED|CONNECTING|DISCONNECTED|SUSPENDED) extra: .*', info,
        )
        if fields is None:
            raise ValueError('unknown_network_state')
        owners = re.findall(r'\bOwnerUid:\s*(\d+)\b', tail)
        if len(owners) > 1 or ('OwnerUid:' in tail and not owners):
            raise ValueError('ambiguous_network_owner')
        result.append({
            'network_id': identity,
            'transport': fields[1],
            'state': fields[2],
            'owner_uid': int(owners[0]) if owners else None,
        })
    if not result:
        raise ValueError('missing_network_records')
    return result
