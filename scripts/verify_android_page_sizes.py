#!/usr/bin/env python3
"""Verify every packaged 64-bit ELF LOAD and RELRO; does not claim runtime QA."""
import argparse
import json
import struct
import zipfile
from pathlib import Path

PAGE = 16384
MACHINES = {'arm64-v8a': 183, 'x86_64': 62}


def verify_elf(data, machine):
    if len(data) < 64 or data[:6] != b'\x7fELF\x02\x01':
        raise ValueError('not little-endian ELF64')
    if struct.unpack_from('<H', data, 18)[0] != machine:
        raise ValueError('wrong ELF architecture')
    offset = struct.unpack_from('<Q', data, 32)[0]
    size, count = struct.unpack_from('<HH', data, 54)
    if size != 56 or not 0 < count <= 512 or offset + count * size > len(data):
        raise ValueError('invalid program headers')
    loads, writable, relros = [], [], []
    for index in range(count):
        kind, flags, file_offset, address, _, file_size, memory_size, alignment = struct.unpack_from(
            '<IIQQQQQQ', data, offset + index * size)
        if kind not in (1, 0x6474e552):
            continue
        if file_size > memory_size or file_offset + file_size > len(data):
            raise ValueError('invalid segment bounds')
        if kind == 1:
            if alignment < PAGE or alignment & (alignment - 1) or file_offset % alignment != address % alignment:
                raise ValueError('LOAD is not 16 KiB aligned')
            loads.append(alignment)
            if flags & 2:
                writable.append((address, address + memory_size))
        else:
            relros.append((address, address + memory_size))
    if not loads:
        raise ValueError('missing LOAD segments')
    for start, end in relros:
        # Bionic protects whole pages. Padding beyond a RELRO-only LOAD is
        # safe, including RELRO headers extending into padding. Real writable
        # LOAD bytes outside RELRO must not share those protected pages.
        rounded_start, rounded_end = start // PAGE * PAGE, (end + PAGE - 1) // PAGE * PAGE
        for a, b in writable:
            overlap_start, overlap_end = max(a, rounded_start), min(b, rounded_end)
            if overlap_start < overlap_end and not (start <= overlap_start and overlap_end <= end):
                raise ValueError('RELRO protection overlaps writable LOAD data')
    return loads


def verify_build_paths(archive, path, prefixes):
    tokens = set()
    for prefix in prefixes:
        value = str(prefix).rstrip('/\\')
        if not value:
            raise ValueError('empty forbidden build path')
        for normalized in (value, value.replace('\\', '/'), value.replace('/', '\\')):
            variants = {normalized, normalized.replace('\\', '\\\\'), normalized.replace('/', '\\/')}
            for variant in variants:
                for boundary in (0, 9, 10, 13, 32, 34, 39, 47, 92, 91, 93, 123, 125, 44, 59, 58):
                    tokens.add(variant.encode() + bytes([boundary]))
    if not tokens:
        return
    overlap = max(map(len, tokens)) - 1
    for info in archive.infolist():
        if info.is_dir():
            continue
        tail = b''
        with archive.open(info) as stream:
            while True:
                chunk = stream.read(1024 * 1024)
                content = tail + (chunk if chunk else b'\0')
                if any(token in content for token in tokens):
                    # Do not echo the operator's path into CI logs.
                    raise ValueError(f'{path.name}:{info.filename}: contains private build path')
                if not chunk:
                    break
                tail = content[-overlap:]


def verify_apks(paths, required, required_libraries=(), forbidden_paths=()):
    records, observed = [], set()
    for path in paths:
        with zipfile.ZipFile(path) as archive:
            names = archive.namelist()
            if len(set(names)) != len(names):
                raise ValueError(f'{path.name}: duplicate ZIP entry')
            verify_build_paths(archive, path, forbidden_paths)
            packaged = {}
            for name in names:
                parts = name.split('/')
                if len(parts) != 3 or parts[0] != 'lib' or not name.endswith('.so'):
                    continue
                abi = parts[1]
                packaged.setdefault(abi, set()).add(parts[2])
                if abi not in MACHINES:
                    if abi not in ('armeabi-v7a', 'x86'):
                        raise ValueError(f'{name}: unknown ABI')
                    continue
                try:
                    loads = verify_elf(archive.read(name), MACHINES[abi])
                    info = archive.getinfo(name)
                    archive.fp.seek(info.header_offset)
                    header = archive.fp.read(30)
                    if len(header) != 30 or header[:4] != b'PK\x03\x04':
                        raise ValueError('invalid local ZIP header')
                    filename_size, extra_size = struct.unpack_from('<HH', header, 26)
                    data_offset = info.header_offset + 30 + filename_size + extra_size
                    if info.compress_type == zipfile.ZIP_STORED and data_offset % PAGE:
                        raise ValueError('uncompressed library is not 16 KiB ZIP aligned')
                    if info.compress_type not in (zipfile.ZIP_STORED, zipfile.ZIP_DEFLATED):
                        raise ValueError('unsupported native library compression')
                except ValueError as error:
                    raise ValueError(f'{path.name}:{name}: {error}') from error
                observed.add(abi)
                records.append({'apk': path.name, 'library': name, 'load_alignment': loads,
                                'zip_storage': 'compressed' if info.compress_type else 'aligned_uncompressed'})
            # ABI 存在不等于核心存在；插件库不能替代实际服务核心。
            if required_libraries and not packaged:
                raise ValueError(f'{path.name}: no native libraries in required release APK')
            for abi, libraries in packaged.items():
                missing = set(required_libraries) - libraries
                if missing:
                    raise ValueError(f'{path.name}:{abi}: missing required libraries: {", ".join(sorted(missing))}')
    if not records or not set(required).issubset(observed):
        raise ValueError('missing required 64-bit ABI libraries')
    return records


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('apks', nargs='+', type=Path)
    parser.add_argument('--required-abi', action='append', choices=MACHINES, default=[])
    parser.add_argument('--required-library', action='append', default=[])
    parser.add_argument('--forbid-path-prefix', action='append', default=[])
    args = parser.parse_args()
    forbidden_paths = [Path.home(), Path.cwd(), *args.forbid_path_prefix]
    try:
        records = verify_apks(args.apks, args.required_abi, args.required_library, forbidden_paths)
    except (ValueError, OSError, zipfile.BadZipFile, struct.error) as error:
        parser.exit(1, f'ERROR: {error}\n')
    print(json.dumps({'elf_16k_pass': True, 'native_zip_16k_pass': True,
                      'libraries': records, 'configured_build_paths_absent': True, 'runtime_verified': False}, indent=2))


if __name__ == '__main__':
    main()
