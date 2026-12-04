/// 仅供 REL-002 的独立 macOS 内测包使用；正式构建保持 false。
const kRel002TestBuild = bool.fromEnvironment('VERSTRO_REL002_TEST_BUILD');

/// Android 独立测试包的限时脱敏诊断；还须核验平台和实际包名。
const kAndroidRel002Diagnostics = bool.fromEnvironment(
  'VERSTRO_ANDROID_REL002_DIAGNOSTICS',
);
