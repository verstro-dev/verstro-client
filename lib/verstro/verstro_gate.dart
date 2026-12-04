// VerstroGate — FlClash main.dart 集成 (阶段 2.3.6)
//
// 在 FlClash Application 外层包一个 auth gate. 未登录 / 无订阅时显示 Verstro
// Login/Register/PlanPicker/UsdtInvoice; 登录后有效订阅时渲染 child (FlClash
// Application), 进入 Mihomo core + 主页. 强制用户必须经 Verstro 流程.
//
// 跟 verstro_test_entry.dart 的 _LoginGate 区别:
// - VerstroGate 是 production main.dart 用的, logged-in 渲染 FlClash Application
// - _LoginGate 是 alpha 测试 entry 用的, logged-in 渲染 简化 AccountPage / PlanPicker
//
// 自动 import + 设默认配置逻辑在 application.dart initState 内 (verstroAutoIntegrate),
// VerstroGate 只负责门禁判定.

import 'package:prism_ui/loading.dart' show ActivityIndicator;
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/window.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'pages/forgot_password_page.dart';
import 'pages/login_page.dart';
import 'pages/plan_picker_page.dart';
import 'pages/register_page.dart';
import 'pages/reset_password_page.dart';
import 'providers/auth_provider.dart';
import 'providers/orders_provider.dart';
import 'subscription_gate_plan.dart';
import 'api/api_exceptions.dart';

class VerstroGate extends ConsumerStatefulWidget {
  /// 登录后有效订阅时渲染的 widget. 通常是 FlClash Application.
  final Widget child;

  final bool requireSubscription;
  final bool embedded;

  const VerstroGate({
    super.key,
    required this.child,
    this.requireSubscription = true,
    this.embedded = false,
  });

  @override
  ConsumerState<VerstroGate> createState() => _VerstroGateState();
}

class _VerstroGateState extends ConsumerState<VerstroGate> {
  _AuthScreen _screen = _AuthScreen.login;
  String _forgotPrefillEmail = '';
  String _resetEmail = ''; // 找回密码: forgot 发码后带到 reset 页 (验证码发往此邮箱)

  @override
  void initState() {
    super.initState();
    // 桌面端原生窗口在 window.init 中创建为隐藏态, 只有 Application(controller._init)
    // 才会调 window.show(). VerstroGate 未登录/无订阅时停在 auth/PlanPicker, 永不进
    // Application → 窗口永不点亮. Windows/Linux 首发暴露此洞: 无窗口 / 进程活着占单实例
    // 锁 / 再点无反应 (macOS 原生窗口默认可见故未暴露). 首帧后主动 show, 与 controller
    // 一致尊重 silentLaunch; 登录后 Application 再 show 幂等无害.
    if (system.isDesktop && !widget.embedded) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (!ref.read(appSettingProvider).silentLaunch) {
          window?.show();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final authAsync = ref.watch(authNotifierProvider);

    return authAsync.when(
      loading: () => const _BootSplash(),
      error: (e, _) => _BootError(error: e),
      data: (state) {
        if (state.isLoggedIn) {
          return widget.requireSubscription
              ? _SubscriptionGate(child: widget.child)
              : widget.child;
        }
        return _buildAuthScreen();
      },
    );
  }

  Widget _buildAuthScreen() {
    switch (_screen) {
      case _AuthScreen.register:
        return _scaffoldThemeWrap(
          VerstroRegisterPage(
            onGoToLogin: () => setState(() => _screen = _AuthScreen.login),
          ),
        );
      case _AuthScreen.forgot:
        return _scaffoldThemeWrap(
          VerstroForgotPasswordPage(
            initialEmail: _forgotPrefillEmail,
            onGoToLogin: () => setState(() => _screen = _AuthScreen.login),
            onGoToReset: (email) => setState(() {
              _resetEmail = email;
              _screen = _AuthScreen.reset;
            }),
          ),
        );
      case _AuthScreen.reset:
        return _scaffoldThemeWrap(
          VerstroResetPasswordPage(
            email: _resetEmail,
            onGoToLogin: () => setState(() => _screen = _AuthScreen.login),
            onResetSuccess: () => setState(() => _screen = _AuthScreen.login),
          ),
        );
      case _AuthScreen.login:
        return _scaffoldThemeWrap(
          VerstroLoginPage(
            onGoToRegister: () =>
                setState(() => _screen = _AuthScreen.register),
            onGoToForgot: (email) => setState(() {
              _forgotPrefillEmail = email;
              _screen = _AuthScreen.forgot;
            }),
          ),
        );
    }
  }

  /// auth screen 是 Verstro 自己的 widget, 没在 FlClash 的 MaterialApp 内.
  /// 用一个最小 MaterialApp 包它, 提供基础 theme + navigator.
  Widget _scaffoldThemeWrap(Widget page) {
    if (widget.embedded) return page;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(defaultPrimaryColor),
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(defaultPrimaryColor),
          brightness: Brightness.dark,
        ),
      ),
      home: page,
    );
  }
}

enum _AuthScreen { login, register, forgot, reset }

/// 已登录后的下一道关: 订阅有效 → child (FlClash Application);
/// 无订阅/已过期 → 强制 PlanPicker (购买后才进 FlClash).
class _SubscriptionGate extends ConsumerWidget {
  final Widget child;

  const _SubscriptionGate({required this.child});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final owner = ref.watch(authNotifierProvider).asData?.value;
    Future<void> leaveSession() async {
      if (!context.mounted ||
          !identical(ref.read(authNotifierProvider).asData?.value, owner)) {
        return;
      }
      await ref.read(authNotifierProvider.notifier).logout();
    }

    final subAsync = ref.watch(subscriptionProvider);
    final sub = subAsync.asData?.value;
    final view = planSubscriptionGate(
      hasData: sub != null,
      hasError: subAsync.hasError,
      isLoading: subAsync.isLoading,
      hasSubscription: sub?.hasSubscription ?? false,
      isExpired: sub?.isExpired ?? false,
    );
    switch (view) {
      case SubscriptionGateView.loading:
        return _BootSplash(message: appLocalizations.vAcctCheckingSubscription);
      case SubscriptionGateView.error:
        final error = subAsync.error;
        final needsSignIn =
            error is TokenInvalidException ||
            error is TokenExpiredException ||
            error is UnauthorizedException;
        return _wrapTheme(
          Scaffold(
            appBar: AppBar(
              title: Text(appLocalizations.vAcctSubQueryFailedTitle),
              actions: [
                IconButton(
                  icon: const Icon(Icons.logout),
                  tooltip: appLocalizations.vPlanLogout,
                  onPressed: leaveSession,
                ),
              ],
            ),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Theme.of(context).colorScheme.error,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      error is BackendException ? error.message : '$error',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    FilledButton.tonal(
                      onPressed: needsSignIn
                          ? leaveSession
                          : () => ref.invalidate(subscriptionProvider),
                      child: Text(
                        needsSignIn
                            ? appLocalizations.vAuthLoginButton
                            : appLocalizations.vAcctRetry,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      case SubscriptionGateView.planPicker:
        return _wrapTheme(const VerstroPlanPickerPage());
      case SubscriptionGateView.application:
        return child;
    }
  }

  Widget _wrapTheme(Widget page) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(defaultPrimaryColor),
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(defaultPrimaryColor),
          brightness: Brightness.dark,
        ),
      ),
      home: page,
    );
  }
}

/// 启动 splash. Auth bootstrap (race + token verify + /me) 时显示.
class _BootSplash extends StatelessWidget {
  final String? message;

  const _BootSplash({this.message});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(defaultPrimaryColor),
          brightness: Brightness.dark,
        ),
      ),
      home: Scaffold(
        backgroundColor: const Color(0xFF1A1A2E),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Verstro 品牌 logo (替代原 deepPurple 盾牌占位)
              ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Image.asset(
                  'assets/images/icon.png',
                  width: 88,
                  height: 88,
                  filterQuality: FilterQuality.medium,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Verstro',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 32),
              const ActivityIndicator(),
              if (message != null) ...[
                const SizedBox(height: 16),
                Text(message!, style: const TextStyle(color: Colors.white70)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _BootError extends StatelessWidget {
  final Object error;

  const _BootError({required this.error});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xFF1A1A2E),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 64,
                  color: Colors.redAccent,
                ),
                const SizedBox(height: 16),
                Text(
                  appLocalizations.vAcctBootFailed,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$error',
                  style: const TextStyle(color: Colors.white70),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
