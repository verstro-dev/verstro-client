# Verstro 1.4.24 release build inputs

`SOURCE_REFS.json` records the pinned client, Mihomo, and Prism UI source trees.
The dependency sources are included in place. Use Flutter 3.50.1 and Go 1.27.1.
The Rust toolchain and platform targets are declared under `plugins/rust_api/rust`.

The packaged builds embed the included Mozilla CA bundle at
`core/Clash.Meta/component/ca/ca-certificates.crt`. Its SHA-256 is
`a41b5d356aea97a529fe27e0f7316d2f9d946d75927476cf9cf1b90637d00505`.
The pinned source and distribution history is
[the CA Extract release](https://curl.se/ca/cacert-2026-09-25.pem).

Run `flutter pub get` before building. The release environment file `env.json`
contains `{"APP_ENV":"stable"}`. Pass it to Flutter with
`--dart-define-from-file=env.json`.

- Android uses Flutter's release APK build with `--split-per-abi`. The
  `scripts/with_android_registrant.py` wrapper prepares the release plugin
  registrant. Use JDK 17, Android SDK 37, and NDK 28.2.13676358.
- macOS uses the Flutter release build and Xcode, once per host architecture.
  Set `FLUTTER_XCODE_ARCHS` to `arm64` or `x86_64`; set
  `FLUTTER_MACOS_ARM64_ONLY=true` for the arm64 release. The app is ad-hoc
  signed and packaged with `hdiutil`.
- Windows and Linux use `dart tool/package.dart windows --env stable` or
  `dart tool/package.dart linux --env stable` on the relevant runner.
  `.github/workflows/build.yaml` documents the environment and pinned steps.
