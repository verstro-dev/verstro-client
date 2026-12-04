# Android 原生运行验证

`quickjs_android_smoke.dart` 是独立 QA 入口，不调用正常 App 的账号、订阅、配置导入或 VPN 启动。仅在已核对的隔离测试设备运行，不覆盖正式客户端。

```sh
flutter test --no-pub test/native/quickjs_lifecycle_test.dart
dart analyze test/native/quickjs_android_smoke.dart test/native/quickjs_lifecycle_test.dart
python3 scripts/with_android_registrant.py -- flutter build apk --debug --no-pub --target-platform android-arm64 \
  --target test/native/quickjs_android_smoke.dart
```

Gradle 从当前固定源码通过 Gomobile 编译 JNI 核心并打包为 `libclash.so`。Flutter 构建钩子从源码构建 QuickJS，将其纳入 `librust_api.so`。APK 回读时核对包内核心与同一 NDK strip 后的固定输入一致，并检查每个打包 ABI 都包含两种库。

安装前核对 APK 包名 `com.verstro.app.dev`、实际版本号、测试签名、SHA256 和目标设备。

报告显示 `pass:true` 时，Android 的 `getpagesize()` 返回 16384，Go 库加载成功，QuickJS 的配置转换、UTF-8、Promise、异常传播和跨请求状态隔离均通过。同时确认 Rust 桥已释放，后台插件已注册。另行读取设备 `getconf PAGE_SIZE`，与应用报告交叉核对。

本入口不产生真实连接、首连事实、Flex用量或付款证明。正常发布仍使用默认`lib/main.dart`及正式签名，并验证与冻结源码对应的原生库；不能把本测试包作为产品升级包发布。

该入口还在后台 isolate 显式初始化 binary messenger 与 Dart 插件注册器，只读取 QA 专用 SharedPreferencesAsync 键并调用 PackageInfo，报告必须包含 `background_plugins:true`。这验证标准 package URI 注册路径，不能替代账号或 VPN 验收。

发布包装器临时为生成注册器添加 `package:verstro_build_registrant/`，并在构建进程组退出后恢复 package_config 和临时 pubspec。先运行 `flutter pub get`，再用包装器执行 `--no-pub` 构建。记录常规发布的冻结源码与构建 ID，并检查发布 APK 内 64 位 ELF 的 16 KiB 对齐、RELRO 和本机构建路径。
