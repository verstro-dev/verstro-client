<div>

[**English**](README.md)

</div>

## FlClash

[![Downloads](https://img.shields.io/github/downloads/chen08209/FlClash/total?style=flat-square&logo=github)](https://github.com/chen08209/FlClash/releases/)[![Last Version](https://img.shields.io/github/release/chen08209/FlClash/all.svg?style=flat-square)](https://github.com/chen08209/FlClash/releases/)[![License](https://img.shields.io/github/license/chen08209/FlClash?style=flat-square)](LICENSE)

[![Channel](https://img.shields.io/badge/Telegram-Channel-blue?style=flat-square&logo=telegram)](https://t.me/FlClash)

基于ClashMeta的多平台代理客户端，简单易用，开源无广告。

on Desktop:
<p style="text-align: center;">
    <img alt="desktop" src="snapshots/desktop.gif">
</p>

on Mobile:
<p style="text-align: center;">
    <img alt="mobile" src="snapshots/mobile.gif">
</p>

## Features

✈️ 多平台: Android, Windows, macOS and Linux

💻 自适应多个屏幕尺寸,多种颜色主题可供选择

💡 基本 Material You 设计, 类[Surfboard](https://github.com/getsurfboard/surfboard)用户界面

☁️ 支持通过WebDAV同步数据

✨ 支持一键导入订阅, 深色模式

## Use

### Linux

⚠️ 使用前请确保安装以下依赖

   ```bash
    sudo apt-get install libayatana-appindicator3-dev
    sudo apt-get install libkeybinder-3.0-dev
   ```

### Android

支持下列操作

   ```bash
    com.follow.clash.action.START
    
    com.follow.clash.action.STOP
    
    com.follow.clash.action.TOGGLE
   ```

## Download

<a href="https://chen08209.github.io/FlClash-fdroid-repo/repo?fingerprint=789D6D32668712EF7672F9E58DEEB15FBD6DCEEC5AE7A4371EA72F2AAE8A12FD"><img alt="Get it on F-Droid" src="snapshots/get-it-on-fdroid.svg" width="200px"/></a> <a href="https://github.com/chen08209/FlClash/releases"><img alt="Get it on GitHub" src="snapshots/get-it-on-github.svg" width="200px"/></a>

## Verstro 客户端源码构建

### FlClash v0.9.5 开发仓检出

Verstro 客户端和包含 Verstro 补丁的 Mihomo 核心均在私有 GitHub 仓库。请使用同时拥有两仓库读取权限的 GitHub SSH 身份。Git 会按记录的提交检出客户端、Mihomo 和上游 Prism UI。

```sh
git submodule sync --recursive
git submodule update --init --recursive
```

此版本使用 Flutter 3.50.1、Go 1.27.x 和 Rust 1.99.0。Android 构建使用 JDK 17、SDK 平台 37 和 NDK 28.2.13676358。Rust 工具链需要 `armv7-linux-androideabi`、`aarch64-linux-android` 和 `x86_64-linux-android` 目标。

#### v0.9.5 Android APK

在客户端源码根目录构建三个 ABI 的 APK。Gradle 生成 Gomobile AAR 并打包为 `libclash.so`，Flutter 原生构建钩子把 QuickJS 编译到 `librust_api.so`。

```sh
flutter pub get
python3 scripts/with_android_registrant.py -- flutter build apk --release --no-pub \
  --target lib/main.dart --split-per-abi \
  --target-platform android-arm,android-arm64,android-x64 --dart-define=APP_ENV=stable
python3 scripts/verify_android_page_sizes.py \
  build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk \
  build/app/outputs/flutter-apk/app-arm64-v8a-release.apk \
  build/app/outputs/flutter-apk/app-x86_64-release.apk \
  --required-abi arm64-v8a --required-abi x86_64 \
  --required-library libclash.so --required-library librust_api.so
```

核对每个 APK 的包名、版本、签名和两种原生库，再验收真机上的 16 KiB 运行。未配置正式签名时，Gradle 使用测试签名及 `com.verstro.app.dev`。真机检查见 [Android 原生运行验证](test/native/README.md)。

## Verstro Android 对应源码构建

本节对应 Verstro 1.4.23 Android 源码候选（已公开的 1.4.22 文件保持不变）；下面保留上游其他平台的通用说明。匿名源码归档已包含固定依赖源码和许可证，`SOURCE_REFS.json` 记录四份来源；从该归档构建无需访问开发仓或执行子模块更新。只有开发仓检出才需要下文的 `git submodule` 步骤。

已在 macOS ARM64 验证：Flutter 3.38.10 / Dart 3.10.x、Go 1.22.4、JDK 17、Android SDK Platform 36 / Build Tools 36.0.0、NDK 28.2.13676358、CMake 3.22.1。Gradle 8.13 / AGP 8.12.2 由仓库配置固定。其他宿主与工具链组合需另行验证。依赖由 `pubspec.lock`、`core/go.mod` / `go.sum` 和固定源码清单给出；首次依赖解析需要访问对应软件源。

在源码根目录执行，先把 NDK 路径换成自己的安装位置，并确保上述工具已就绪：

```bash
flutter pub get
export ANDROID_NDK="/absolute/path/to/android-sdk/ndk/28.2.13676358"
export GOTOOLCHAIN=go1.22.4
export CGO_CFLAGS='-O3 -Werror'
dart setup.dart android --out core --env stable
python3 scripts/with_android_registrant.py -- flutter build apk --release --no-pub --split-per-abi \
  --target lib/main.dart --build-name 1.4.22 --build-number 24900 --dart-define=APP_ENV=stable
python3 scripts/verify_android_page_sizes.py \
  build/app/outputs/flutter-apk/app-arm64-v8a-release.apk \
  build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk \
  build/app/outputs/flutter-apk/app-x86_64-release.apk \
  --required-abi arm64-v8a --required-abi x86_64 \
  --required-library libclash.so --required-library libfastdev_quickjs_runtime.so
```

Go 核心输出必须留在 `libclash/android/<ABI>/libclash.so` 和 `libclash/android/includes/<ABI>/`，Gradle 会从这里复制 JNI 输入。核心使用 `with_gvisor`、c-shared、trimpath 和禁用自动 VCS stamp；生成文件不能代替固定源码清单。QuickJS 从随附的固定 0.3.5 C/C++ 源码由 NDK 构建，保留其许可证。发布包装器仅在构建期间为 Dart 生成注册器提供标准 package URI；构建子进程组结束后恢复原 package_config，已有锁或未知外部修改时保留现场并失败。请勿绕过包装器或在其运行时并发执行 pub get。

没有自己的发布密钥时，构建回落为测试签名及 `com.verstro.app.dev`。arm64、armv7、x64 的实际 versionCode 分别为26900、25900、28900，以 APK 回读为准；测试包不能冒原生产证书升级。正式发布校验器还要求原生产 package / 版本 / signer；原生产私钥不属于源码归档。普通源码构建无需登录服务账号或启动 VPN，构建脚本不安装、上传或部署。页大小检查覆盖64位原生 ELF/ZIP和每包必需库，不代替实际16KiB运行；独立原生检查入口与范围见 [test/native/README.md](test/native/README.md)。

## Build

1. 更新 submodules
   ```bash
   git submodule update --init --recursive
   ```

2. 安装 `Flutter` 以及 `Golang` 环境

3. 构建应用

    - android

        1. 安装  `Android SDK` ,  `Android NDK`

        2. 设置 `ANDROID_NDK` 环境变量

        3. 运行构建脚本

           ```bash
           dart .\setup.dart android
           ```

    - windows

        1. 你需要一个windows客户端

        2. 安装 `Gcc`，`Inno Setup`

        3. 运行构建脚本

           ```bash
           dart .\setup.dart windows --arch <arm64 | amd64>
           ```

    - linux

        1. 你需要一个linux客户端

        2. 运行构建脚本

           ```bash
           dart .\setup.dart linux --arch <arm64 | amd64>
           ```

    - macOS

        1. 你需要一个macOS客户端

        2. 运行构建脚本

           ```bash
           dart .\setup.dart macos --arch <arm64 | amd64>
           ```

## Star History

支持开发者的最简单方式是点击页面顶部的星标（⭐）。

<p style="text-align: center;">
    <a href="https://api.star-history.com/svg?repos=chen08209/FlClash&Date">
        <img alt="start" width=50% src="https://api.star-history.com/svg?repos=chen08209/FlClash&Date"/>
    </a>
</p>
### Verstro 连接建立修复（2026-10-27）

普通 TCP 的连接、TLS 与协议首写共用15秒建立预算；更早的调用方取消和探针租约截止仍优先，正常已建立转发保持原生命周期。改进延迟握手并收口阻塞首写；节点可达性继续按实际网络验证。
