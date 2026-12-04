import importlib.util
import struct
import tempfile
import unittest
import zipfile
from pathlib import Path

spec = importlib.util.spec_from_file_location('pages', Path(__file__).with_name('verify_android_page_sizes.py'))
pages = importlib.util.module_from_spec(spec)
spec.loader.exec_module(pages)


def elf(alignment=16384, relro_end=16384, address=0, machine=183):
    data = bytearray(512)
    data[:6] = b'\x7fELF\x02\x01'
    struct.pack_into('<H', data, 18, machine)
    struct.pack_into('<Q', data, 32, 64)
    struct.pack_into('<HH', data, 54, 56, 2)
    struct.pack_into('<IIQQQQQQ', data, 64, 1, 6, 0, address, 0, 512, 16384, alignment)
    struct.pack_into('<IIQQQQQQ', data, 120, 0x6474e552, 4, 0, 0, 0, 512, relro_end, 1)
    return bytes(data)


class PageSizesTest(unittest.TestCase):
    def test_real_alignment_and_relro(self):
        self.assertEqual(pages.verify_elf(elf(), 183), [16384])
        for data in (elf(4096), elf(32768, address=16384), elf(relro_end=4096), elf(address=1), elf(machine=62), elf()[:130]):
            with self.assertRaises(ValueError):
                pages.verify_elf(data, 183)

    def test_relro_own_load_is_safe_without_writable_tail(self):
        data = bytearray(elf(relro_end=4096))
        struct.pack_into('<Q', data, 64 + 40, 4096)
        self.assertEqual(pages.verify_elf(bytes(data), 183), [16384])
        # AndroidX also pads RELRO beyond the actual LOAD's memory end.
        struct.pack_into('<Q', data, 64 + 40, 512)
        self.assertEqual(pages.verify_elf(bytes(data), 183), [16384])

    def test_apk_checks_all_libraries_and_requires_abi(self):
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / 'candidate.apk'
            with zipfile.ZipFile(path, 'w', compression=zipfile.ZIP_DEFLATED) as archive:
                archive.writestr('lib/arm64-v8a/libgood.so', elf())
                archive.writestr('lib/arm64-v8a/libquickjs.so', elf(4096))
            with self.assertRaisesRegex(ValueError, 'libquickjs'):
                pages.verify_apks([path], ['arm64-v8a'])
            with zipfile.ZipFile(path, 'w', compression=zipfile.ZIP_DEFLATED) as archive:
                archive.writestr('lib/arm64-v8a/libgood.so', elf())
            self.assertEqual(len(pages.verify_apks([path], ['arm64-v8a'])), 1)
            with self.assertRaises(ValueError):
                pages.verify_apks([path], ['x86_64'])

    def test_uncompressed_zip_requires_native_page_alignment(self):
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / 'native.apk'
            name = 'lib/arm64-v8a/libgood.so'
            with zipfile.ZipFile(path, 'w') as archive:
                archive.writestr(name, elf())
            with self.assertRaisesRegex(ValueError, 'ZIP aligned'):
                pages.verify_apks([path], ['arm64-v8a'])
            info = zipfile.ZipInfo(name)
            padding = 16384 - 30 - len(name.encode())
            info.extra = struct.pack('<HH', 0xffff, padding - 4) + bytes(padding - 4)
            with zipfile.ZipFile(path, 'w') as archive:
                archive.writestr(info, elf())
            self.assertEqual(len(pages.verify_apks([path], ['arm64-v8a'])), 1)

    def test_release_must_include_required_libraries_for_every_packaged_abi(self):
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / 'candidate.apk'
            with zipfile.ZipFile(path, 'w', compression=zipfile.ZIP_DEFLATED) as archive:
                archive.writestr('lib/arm64-v8a/libclash.so', elf())
                archive.writestr('lib/x86_64/libflutter.so', elf(machine=62))
            with self.assertRaisesRegex(ValueError, 'x86_64.*libclash'):
                pages.verify_apks([path], ['arm64-v8a', 'x86_64'], ['libclash.so'])
            with zipfile.ZipFile(path, 'a', compression=zipfile.ZIP_DEFLATED) as archive:
                archive.writestr('lib/x86_64/libclash.so', elf(machine=62))
                archive.writestr('lib/armeabi-v7a/libflutter.so', b'32-bit placeholder')
            with self.assertRaisesRegex(ValueError, 'armeabi-v7a.*libclash'):
                pages.verify_apks([path], ['arm64-v8a', 'x86_64'], ['libclash.so'])
            with zipfile.ZipFile(path, 'a', compression=zipfile.ZIP_DEFLATED) as archive:
                archive.writestr('lib/armeabi-v7a/libclash.so', b'32-bit placeholder')
            self.assertEqual(3, len(pages.verify_apks([path], ['arm64-v8a', 'x86_64'], ['libclash.so'])))

    def test_empty_native_apk_cannot_hide_behind_other_valid_packages(self):
        with tempfile.TemporaryDirectory() as folder:
            good, empty = Path(folder) / 'good.apk', Path(folder) / 'empty.apk'
            with zipfile.ZipFile(good, 'w', compression=zipfile.ZIP_DEFLATED) as archive:
                archive.writestr('lib/arm64-v8a/libclash.so', elf())
                archive.writestr('lib/x86_64/libclash.so', elf(machine=62))
            with zipfile.ZipFile(empty, 'w') as archive:
                archive.writestr('AndroidManifest.xml', b'fixture')
            with self.assertRaisesRegex(ValueError, 'empty.apk.*no native'):
                pages.verify_apks([good, empty], ['arm64-v8a', 'x86_64'], ['libclash.so'])

    def test_private_build_paths_in_native_and_assets_fail_without_echoing_paths(self):
        prefix = '/Users/private-build'
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / 'candidate.apk'
            for name in ('lib/arm64-v8a/libapp.so', 'lib/armeabi-v7a/libclash.so', 'assets/NativeAssetsManifest.json'):
                with self.subTest(entry=name), zipfile.ZipFile(path, 'w', compression=zipfile.ZIP_DEFLATED) as archive:
                    archive.writestr('lib/arm64-v8a/libsafe.so', elf())
                    archive.writestr(name, elf() + (prefix + '/project/source.dart').encode())
                with self.assertRaises(ValueError) as raised:
                    pages.verify_apks([path], ['arm64-v8a'], [], [prefix])
                self.assertIn(name, str(raised.exception))
                self.assertNotIn(prefix, str(raised.exception))

    def test_virtual_registrant_uri_is_safe_and_windows_paths_are_detected(self):
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / 'candidate.apk'
            prefix = 'C:\\Users\\private-build'
            with zipfile.ZipFile(path, 'w', compression=zipfile.ZIP_DEFLATED) as archive:
                archive.writestr('lib/arm64-v8a/libapp.so', elf() + b'org-verstro-source:/.dart_tool/flutter_build/dart_plugin_registrant.dart')
            self.assertEqual(1, len(pages.verify_apks([path], ['arm64-v8a'], [], [prefix])))
            with zipfile.ZipFile(path, 'a', compression=zipfile.ZIP_DEFLATED) as archive:
                archive.writestr('assets/plugin.json', b'file:///C:/Users/private-build/project/generated.dart')
            with self.assertRaisesRegex(ValueError, 'plugin.json'):
                pages.verify_apks([path], ['arm64-v8a'], [], [prefix])

    def test_private_path_split_across_stream_chunks_is_rejected(self):
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / 'candidate.apk'
            with zipfile.ZipFile(path, 'w', compression=zipfile.ZIP_DEFLATED) as archive:
                archive.writestr('lib/arm64-v8a/libsafe.so', elf())
                archive.writestr('assets/source.json', b'x' * (1024 * 1024 - 5) + b'/Users/private-build/project')
            with self.assertRaisesRegex(ValueError, 'source.json'):
                pages.verify_apks([path], ['arm64-v8a'], [], ['/Users/private-build'])

    def test_bare_and_json_escaped_build_roots_are_rejected(self):
        import json
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / 'candidate.apk'
            cases = [('/Users/private-build', b'/Users/private-build'),
                     ('/Users/private-build', b'{"root":"/Users/private-build"}'),
                     ('C:\\Users\\private-build', json.dumps({'root': 'C:\\Users\\private-build\\project'}).encode())]
            for prefix, payload in cases:
                with self.subTest(payload_type='root variant'), zipfile.ZipFile(path, 'w', compression=zipfile.ZIP_DEFLATED) as archive:
                    archive.writestr('lib/arm64-v8a/libsafe.so', elf())
                    archive.writestr('assets/root.json', payload)
                with self.assertRaisesRegex(ValueError, 'root.json'):
                    pages.verify_apks([path], ['arm64-v8a'], [], [prefix])

    def test_related_directory_name_at_chunk_boundary_is_not_the_private_root(self):
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / 'candidate.apk'
            prefix = b'/Users/private-build'
            with zipfile.ZipFile(path, 'w', compression=zipfile.ZIP_DEFLATED) as archive:
                archive.writestr('lib/arm64-v8a/libsafe.so', elf())
                archive.writestr('assets/safe.json', b'x' * (1024 * 1024 - len(prefix)) + prefix + b'-other/project')
            self.assertEqual(1, len(pages.verify_apks([path], ['arm64-v8a'], [], [prefix.decode()])))

    def test_empty_or_only_32bit_cannot_pass(self):
        with tempfile.TemporaryDirectory() as folder:
            path = Path(folder) / 'empty.apk'
            with zipfile.ZipFile(path, 'w') as archive:
                archive.writestr('lib/armeabi-v7a/lib32.so', b'not ELF64')
            with self.assertRaises(ValueError):
                pages.verify_apks([path], [])


if __name__ == '__main__':
    unittest.main()
