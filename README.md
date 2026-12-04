<div>

[**简体中文**](README_zh_CN.md)

</div>

## FlClash

[![Downloads](https://img.shields.io/github/downloads/chen08209/FlClash/total?style=flat-square&logo=github)](https://github.com/chen08209/FlClash/releases/)[![Last Version](https://img.shields.io/github/release/chen08209/FlClash/all.svg?style=flat-square)](https://github.com/chen08209/FlClash/releases/)[![License](https://img.shields.io/github/license/chen08209/FlClash?style=flat-square)](LICENSE)

[![Channel](https://img.shields.io/badge/Telegram-Channel-blue?style=flat-square&logo=telegram)](https://t.me/FlClash)

A multi-platform proxy client based on ClashMeta, simple and easy to use, open-source and ad-free.

on Desktop:
<p style="text-align: center;">
    <img alt="desktop" src="snapshots/desktop.gif">
</p>

on Mobile:
<p style="text-align: center;">
    <img alt="mobile" src="snapshots/mobile.gif">
</p>

## Features

✈️ Multi-platform: Android, Windows, macOS and Linux

💻 Adaptive multiple screen sizes, Multiple color themes available

💡 Based on Material You Design, [Surfboard](https://github.com/getsurfboard/surfboard)-like UI

☁️ Supports data sync via WebDAV

✨ Support subscription link, Dark mode

## Use

### Linux

⚠️ Make sure to install the following dependencies before using them

   ```bash
    sudo apt-get install libayatana-appindicator3-dev
    sudo apt-get install libkeybinder-3.0-dev
   ```

### Android

Support the following actions

   ```bash
    com.follow.clash.action.START
    
    com.follow.clash.action.STOP
    
    com.follow.clash.action.TOGGLE
   ```

## Download

<a href="https://chen08209.github.io/FlClash-fdroid-repo/repo?fingerprint=789D6D32668712EF7672F9E58DEEB15FBD6DCEEC5AE7A4371EA72F2AAE8A12FD"><img alt="Get it on F-Droid" src="snapshots/get-it-on-fdroid.svg" width="200px"/></a> <a href="https://github.com/chen08209/FlClash/releases"><img alt="Get it on GitHub" src="snapshots/get-it-on-github.svg" width="200px"/></a>

### Verstro v0.9.5 development checkout

The Verstro client and its patched Mihomo core are private GitHub repositories. Use a GitHub SSH identity with read access to both repositories. Git checks out the app, the patched core, and the upstream Prism UI at their recorded commits.

```sh
git submodule sync --recursive
git submodule update --init --recursive
```

This checkout uses Flutter 3.50.1, Go 1.27.x and Rust 1.99.0. Android uses SDK 37 and NDK 28.2.13676358. The Android build generates the gomobile AAR and builds the bundled Rust runtime through Flutter's native asset hook. The archived Android releases follow the earlier build steps described below.

## Build

For the verified Verstro Android source build, flattened dependency archive, toolchain, signing and native checks, see [Verstro Android 对应源码构建](README_zh_CN.md#verstro-android-对应源码构建).



1. Update submodules
   ```bash
   git submodule update --init --recursive
   ```

2. Install `Flutter` and `Golang` environment

3. Build Application

    - android

        1. Install  `Android SDK` ,  `Android NDK`

        2. Set `ANDROID_NDK` environment variables

        3. Run Build script

           ```bash
           dart .\setup.dart android
           ```

    - windows

        1. You need a windows client

        2. Install  `Gcc`，`Inno Setup`

        3. Run build script

           ```bash
           dart .\setup.dart windows --arch <arm64 | amd64>
           ```

    - linux

        1. You need a linux client

        2. Run build script

           ```bash
           dart .\setup.dart linux --arch <arm64 | amd64>
           ```

    - macOS

        1. You need a macOS client

        2. Run build script

           ```bash
           dart .\setup.dart macos --arch <arm64 | amd64>
           ```

## Star

The easiest way to support developers is to click on the star (⭐) at the top of the page.

<p style="text-align: center;">
    <a href="https://api.star-history.com/svg?repos=chen08209/FlClash&Date">
        <img alt="start" width=50% src="https://api.star-history.com/svg?repos=chen08209/FlClash&Date"/>
    </a>
</p>
### Verstro connection setup update — 2026-10-27

Ordinary TCP setup shares a 15-second budget across connection, TLS and the initial protocol write. Earlier caller cancellation and probe leases still take precedence; established forwarding keeps its original lifetime. This improves delayed handshakes and cancels blocked initial writes. Reachability depends on the actual network path.

### Verstro 会话恢复 — 2026-10-28

订阅读取遇到失效/过期凭据时提供“登录”，普通网络错误仍可重试。退出先拆除当前代理会话，再按原登录意图、账号和凭据归属清理；旧退出或旧 `/me` 响应不能覆盖新登录，同秒签发相同 JWT 也保留新登录意图。邮箱保留。826 项 Flutter 测试通过，包括延迟退出、旧错误按钮与同账号同凭据再登录；这是源码验收，尚未更新手机或公开制品。

### 退款后的历史展示 — 2026-10-28

历史中的 active 是已存在的权益记录，并不保证仍有可用流量；展示改为“权益已入账”，退款/未知/冻结明细继续保留。购买面板仅使用自己带原单恢复操作的分页历史，其余账户页仍显示历史。4 个新用例先红后绿，830 项完整 Flutter 测试及修改范围分析通过。新历史展示尚未更新手机；26910 手机已验证重新登录和退款后精确余额0/0/2,847,239B。
