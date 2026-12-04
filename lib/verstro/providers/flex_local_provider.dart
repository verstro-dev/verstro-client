import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../api/flex_local_models.dart';
import 'auth_provider.dart';
import 'backend_api_provider.dart';
import 'orders_provider.dart';

// 默认隐藏、无来源；只有显式本地预览/测试才允许装配可信来源。
// 不猜测 HTTP 路径，不复用期限订单、Credit 或登录票据创建演示余额。
final flexLocalPreviewProvider = Provider<bool>(
  (ref) => const bool.fromEnvironment('VERSTRO_FLEX_LOCAL_PREVIEW'),
);
final flexLocalCursorProvider =
    NotifierProvider.autoDispose<FlexLocalCursor, String?>(FlexLocalCursor.new);

class FlexLocalCursor extends Notifier<String?> {
  @override
  String? build() {
    ref.watch(authNotifierProvider);
    return null;
  }

  void show(String? afterID) {
    if (state == afterID) {
      ref.invalidate(flexLocalDataProvider);
    } else {
      state = afterID;
    }
  }
}

typedef FlexLocalSource = Future<FlexLocalData?> Function(int userID);
final flexLocalSourceProvider = Provider<FlexLocalSource?>((ref) {
  if (!ref.watch(flexLocalPreviewProvider)) return null;
  final afterID = ref.watch(flexLocalCursorProvider);
  return (_) async {
    final api = await ref.read(backendApiProvider.future);
    return api.readFlexLocalPreview(afterID: afterID);
  };
});
final flexLocalDataProvider = FutureProvider.autoDispose<FlexLocalData?>((
  ref,
) async {
  if (!ref.watch(flexLocalPreviewProvider)) return null;
  final auth = ref.watch(authNotifierProvider);
  if (auth.isLoading || auth.hasError || auth.value?.isLoggedIn != true) {
    return null;
  }
  ref.watch(flexLocalCursorProvider);
  final source = ref.watch(flexLocalSourceProvider);
  if (source == null) return null;
  return source(auth.value!.user!.id);
}, retry: (_, _) => null);

// Only an authenticated server-selected Flex account starts these reads.
final flexAccountHistoryCursorProvider =
    NotifierProvider.autoDispose<FlexAccountHistoryCursor, String?>(
      FlexAccountHistoryCursor.new,
    );

class FlexAccountHistoryCursor extends Notifier<String?> {
  @override
  String? build() {
    ref.watch(authNotifierProvider);
    return null;
  }

  void show(String? afterID) {
    if (state == afterID) {
      ref.invalidate(flexAccountHistoryProvider);
    } else {
      state = afterID;
    }
  }
}

typedef FlexAccountHistorySource =
    Future<FlexLocalOrdersPage?> Function(
      String? afterID,
      bool Function() current,
    );
final flexAccountHistorySourceProvider = Provider<FlexAccountHistorySource>(
  (ref) => (afterID, current) async {
    final api = await ref.read(backendApiProvider.future);
    return api.getFlexOrderHistory(afterID: afterID, current: current);
  },
);
final flexAccountHistoryProvider =
    FutureProvider.autoDispose<FlexLocalOrdersPage?>((ref) async {
      final auth = ref.watch(authNotifierProvider),
          sub = ref.watch(subscriptionProvider);
      if (auth.isLoading ||
          auth.hasError ||
          auth.value?.isLoggedIn != true ||
          sub.isLoading ||
          sub.hasError ||
          sub.value?.flexConnection == null) {
        return null;
      }
      final cursor = ref.watch(flexAccountHistoryCursorProvider);
      var current = true;
      ref.onDispose(() => current = false);
      return ref.watch(flexAccountHistorySourceProvider)(
        cursor,
        () => current && ref.mounted,
      );
    }, retry: (_, _) => null);
