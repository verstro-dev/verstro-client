import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../api/backend_api.dart';
import '../api/api_exceptions.dart';
import '../api/flex_sales_models.dart';
import '../api/flex_local_models.dart';
import '../providers/auth_provider.dart';
import '../providers/backend_api_provider.dart';
import '../providers/orders_provider.dart';
import 'flex_local_card.dart';
import 'current_account_service_card.dart';

class FlexSalesPanel extends ConsumerStatefulWidget {
  const FlexSalesPanel({super.key, required this.enabled, this.initialOrderID});
  final bool enabled;
  final String? initialOrderID;
  @override
  ConsumerState<FlexSalesPanel> createState() => _FlexSalesPanelState();
}

class _FlexSalesPanelState extends ConsumerState<FlexSalesPanel> {
  int _epoch = 0;
  bool _busy = false, _ack = false;
  String? _error, _orderID;
  FlexSaleOffer? _offer;
  FlexPaymentDetail? _detail;
  FlexLocalOrdersPage? _history;
  Map<String, dynamic>? _attempt;
  Timer? _timer;
  BackendApi? _api;
  String? _apiBase;
  int _ticks = 0;
  bool _openedInitial = false;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.enabled) _load();
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _ticks++;
      if (_api != null && _apiBase != _api!.baseUrl) {
        _epoch++;
        setState(() {
          _offer = null;
          _detail = null;
          _orderID = null;
          _history = null;
          _attempt = null;
          _ack = false;
          _busy = false;
          _api = null;
          _apiBase = null;
        });
        _load();
        return;
      }
      if (mounted && widget.enabled && !_busy) {
        if (_orderID != null && _ticks % 5 == 0) {
          _readOrder(_orderID!);
        } else {
          setState(() {});
        }
      }
    });
  }

  @override
  void didUpdateWidget(covariant FlexSalesPanel old) {
    super.didUpdateWidget(old);
    if (!widget.enabled) {
      _epoch++;
      _offer = null;
      _detail = null;
      _history = null;
      _busy = false;
    } else if (!old.enabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _load();
      });
    }
  }

  @override
  void dispose() {
    _epoch++;
    _timer?.cancel();
    super.dispose();
  }

  bool _current(int e, Object auth, BackendApi api, String base) =>
      api.baseUrl == base &&
      mounted &&
      widget.enabled &&
      e == _epoch &&
      identical(ref.read(authNotifierProvider), auth) &&
      identical(ref.read(backendApiProvider).value, api);
  String _key(BackendApi api, int uid) =>
      'verstro_flex_purchase_v1_${Uri.encodeComponent(api.baseUrl)}_$uid';
  List<String> get _t {
    final l = Localizations.localeOf(context);
    return l.languageCode == 'en'
        ? _en
        : (l.scriptCode == 'Hant' || ['TW', 'HK'].contains(l.countryCode))
        ? _hant
        : _zh;
  }

  Future<void> _load({String? afterID}) async {
    if (_busy || !widget.enabled) return;
    final auth = ref.read(authNotifierProvider);
    final uid = auth.value?.user?.id;
    if (auth.isLoading ||
        auth.hasError ||
        uid == null ||
        auth.value?.isLoggedIn != true) {
      return;
    }
    final e = ++_epoch;
    setState(() {
      _busy = true;
      _error = null;
      _offer = null;
      _detail = null;
      _ack = false;
    });
    try {
      final api = await ref.read(backendApiProvider.future);
      final base = api.baseUrl;
      if (!_current(e, auth, api, base)) return;
      _api = api;
      _apiBase = base;
      final prefs = await SharedPreferences.getInstance();
      if (!_current(e, auth, api, base)) return;
      final saved = prefs.getString(_key(api, uid));
      if (saved != null) {
        final value = jsonDecode(saved);
        if (value is! Map<String, dynamic> ||
            value['idempotency_key'] is! String) {
          throw const FormatException();
        }
        _attempt = value;
      }
      try {
        final q = await api.getFlexOffer(
          current: () => _current(e, auth, api, base),
        );
        if (_current(e, auth, api, base)) _offer = q;
      } catch (_) {
        /* Closed sale must not hide recovery history. */
      }
      final history = await api.getFlexOrderHistory(
        afterID: afterID,
        current: () => _current(e, auth, api, base),
      );
      if (!_current(e, auth, api, base)) return;
      setState(() {
        _history = history;
        _busy = false;
      });
    } catch (_) {
      if (mounted && e == _epoch) {
        setState(() {
          _error = _t[2];
          _busy = false;
          _detail = null;
        });
      }
    }
    if (mounted &&
        e == _epoch &&
        !_busy &&
        !_openedInitial &&
        widget.initialOrderID != null) {
      _openedInitial = true;
      await _readOrder(widget.initialOrderID!);
    }
  }

  Future<void> _purchase() async {
    if (_busy ||
        !widget.enabled ||
        (_attempt == null &&
            (!_ack ||
                _offer == null ||
                !_offer!.expiresAt.isAfter(DateTime.now())))) {
      return;
    }
    final auth = ref.read(authNotifierProvider),
        uid = ref.read(authNotifierProvider).value?.user?.id;
    final api = _api;
    final base = _apiBase;
    if (uid == null || api == null || base == null || api.baseUrl != base) {
      return;
    }
    final e = ++_epoch;
    setState(() {
      _busy = true;
      _error = null;
      _detail = null;
    });
    try {
      if (_attempt == null) {
        final r = Random.secure(), b = List.generate(16, (_) => r.nextInt(256));
        b[6] = (b[6] & 15) | 64;
        b[8] = (b[8] & 63) | 128;
        final h = b.map((n) => n.toRadixString(16).padLeft(2, '0')).join();
        final key =
            '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-${h.substring(16, 20)}-${h.substring(20)}';
        _attempt = _offer!.request(key);
      }
      final prefs = await SharedPreferences.getInstance();
      if (!_current(e, auth, api, base)) return;
      if (!await prefs.setString(_key(api, uid), jsonEncode(_attempt))) {
        throw StateError('purchase intent not durable');
      }
      if (!_current(e, auth, api, base)) return;
      final detail = await api.createFlexPurchase(
        _attempt!,
        current: () => _current(e, auth, api, base),
      );
      if (!_current(e, auth, api, base)) return;
      if (detail == null) throw const FormatException();
      if (!await prefs.remove(_key(api, uid))) {
        throw StateError('cannot retire confirmed intent');
      }
      if (!_current(e, auth, api, base)) return;
      setState(() {
        _attempt = null;
        _detail = detail;
        _orderID = detail.id;
        _busy = false;
        _offer = null;
        _ack = false;
      });
    } catch (failure) {
      if (_current(e, auth, api, base) &&
          failure is BackendException &&
          failure.code == 'flex_direct_quote_changed') {
        final prefs = await SharedPreferences.getInstance();
        if (!_current(e, auth, api, base)) {
          return;
        }
        final stored = jsonEncode(_attempt);
        if (prefs.getString(_key(api, uid)) == stored) {
          await prefs.remove(_key(api, uid));
        }
        if (!_current(e, auth, api, base)) {
          return;
        }
        setState(() {
          _attempt = null;
          _offer = null;
          _ack = false;
          _busy = false;
        });
        await _load();
        return;
      }
      if (mounted && e == _epoch) {
        setState(() {
          _error = _t[10];
          _detail = null;
          _busy = false;
        });
      }
    }
  }

  Future<void> _readOrder(String id) async {
    if (_busy || !widget.enabled) return;
    final auth = ref.read(authNotifierProvider);
    final e = ++_epoch;
    setState(() {
      _busy = true;
      _error = null;
      _detail = null;
      _orderID = id;
    });
    try {
      final api = await ref.read(backendApiProvider.future);
      final base = _apiBase;
      if (base == null || api.baseUrl != base) {
        throw const FormatException();
      }
      if (!_current(e, auth, api, base)) return;
      final d = await api.getFlexPayment(
        id,
        current: () => _current(e, auth, api, base),
      );
      if (!_current(e, auth, api, base)) return;
      if (d == null) throw const FormatException();
      setState(() {
        _detail = d;
        _busy = false;
      });
      if (d.status == 'finished') {
        ref.invalidate(subscriptionProvider);
      }
    } catch (_) {
      if (mounted && e == _epoch) {
        setState(() {
          _error = _t[2];
          _busy = false;
        });
      }
    }
  }

  String _status(String s) {
    final en = _t == _en, hant = _t == _hant;
    final index = const [
      'created',
      'waiting',
      'partially_paid',
      'confirming',
      'paid',
      'confirmed',
      'finished',
      'expired',
      'cancelled',
    ].indexOf(s);
    return (en
        ? const [
            'Awaiting payment',
            'Awaiting payment',
            'Partially received',
            'Confirming payment',
            'Payment recorded',
            'Payment recorded',
            'Payment received; see service status above',
            'Payment window ended',
            'Cancelled',
          ]
        : hant
        ? const [
            '等待付款',
            '等待付款',
            '已部分到帳',
            '到帳確認中',
            '款項已記錄',
            '款項已記錄',
            '已到帳；服務狀態請見上方',
            '付款視窗已結束',
            '已取消',
          ]
        : const [
            '等待付款',
            '等待付款',
            '已部分到账',
            '到账确认中',
            '款项已记录',
            '款项已记录',
            '已到账；服务状态请见上方',
            '付款窗口已结束',
            '已取消',
          ])[index];
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(backendApiProvider, (previous, next) {
      if (!identical(previous?.value, next.value)) {
        _epoch++;
        _api = null;
        _apiBase = null;
        _offer = null;
        _detail = null;
        _orderID = null;
        _history = null;
        _attempt = null;
        _ack = false;
        _busy = false;
        _error = null;
        if (mounted) {
          setState(() {});
        }
        if (!next.isLoading && !next.hasError) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && widget.enabled) _load();
          });
        }
      }
    });
    ref.listen(authNotifierProvider, (previous, next) {
      if (!identical(previous, next)) {
        _epoch++;
        _offer = null;
        _detail = null;
        _history = null;
        _attempt = null;
        _orderID = null;
        _ack = false;
        _busy = false;
        _error = null;
        if (mounted) {
          setState(() {});
        }
        if (!next.isLoading &&
            !next.hasError &&
            next.value?.isLoggedIn == true) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && widget.enabled) _load();
          });
        }
      }
    });
    final t = _t, offer = _offer, detail = _detail;
    final payable =
        widget.enabled &&
        !_busy &&
        detail?.payable == true &&
        detail!.expiresAt.isAfter(DateTime.now());
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // This panel owns the paged history and its original-order recovery action.
        const CurrentAccountServiceCard(
          showPurchaseActions: false,
          showHistory: false,
        ),
        Text(
          'Flex · 100 GiB',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        Text(t[0]),
        Text(t[1]),
        if (_busy) const LinearProgressIndicator(),
        if (_error != null) Text(_error!),
        if (_orderID == null) ...[
          Text(
            offer == null ? t[3] : '9.90 USDT · ${offer.expiresAt.toLocal()}',
          ),
          if (offer != null) Text(t[18]),
          if (offer != null)
            CheckboxListTile(
              value: _ack,
              onChanged: _busy ? null : (v) => setState(() => _ack = v == true),
              title: Text(t[4]),
            ),
          SelectableText('https://verstro.com/terms'),
          FilledButton(
            onPressed:
                widget.enabled &&
                    !_busy &&
                    (_attempt != null ||
                        (_ack &&
                            offer != null &&
                            offer.expiresAt.isAfter(DateTime.now())))
                ? _purchase
                : null,
            child: Text(_attempt != null ? t[9] : t[5]),
          ),
        ] else ...[
          Text('${t[6]} #$_orderID'),
          if (detail != null) ...[
            Text('${t[11]}: ${_status(detail.status)}'),
            Text(
              '${t[12]}: ${detail.amount} USDT · ${t[13]}: ${detail.received} USDT',
            ),
            if (payable) ...[
              Text(
                '${t[14]}: ${detail.remaining} USDT',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              Text('USDT · TRC20 / Tron'),
              SelectableText(detail.address!),
              Text('${t[15]}: ${detail.expiresAt.toLocal()}'),
              Text(t[16]),
            ] else
              Text(t[17]),
          ],
          TextButton(
            onPressed: _busy ? null : () => _readOrder(_orderID!),
            child: Text(t[7]),
          ),
          TextButton(
            onPressed: _busy
                ? null
                : () {
                    setState(() {
                      _orderID = null;
                      _detail = null;
                    });
                    _load();
                  },
            child: Text(t[8]),
          ),
        ],
        const Divider(),
        FlexOrderHistorySection(
          history: _history,
          onPage: (id) => _load(afterID: id),
          onOrder: (id) => _readOrder(id),
        ),
        TextButton(onPressed: _busy ? null : () => _load(), child: Text(t[7])),
        Text(t[19]),
        SelectableText('feedback@verstro.com'),
      ],
    );
  }
}

const _zh = [
  '用完为止；标准档自动选线，无商业到期日。',
  '9.90 USDT基价另加0–0.99识别尾数；实际应付额全部计入现金本金，按消费及退款规则处理。',
  '资料暂不可用。请刷新后核对，勿据旧地址转账。',
  '目前无法取得有效购买报价；既有订单仍可恢复。',
  '我已阅读条款，并同意实际应付额及消费、原路退款与停止规则。',
  '确认并创建付款单',
  '订单',
  '刷新记录',
  '返回购买与历史',
  '恢复同一次建单',
  '结果未知，先恢复同一次建单或打开历史记录；请勿重复转账。',
  '记录状态',
  '实际本金',
  '已收款',
  '本次仍需付款',
  '付款窗口',
  '仅按本页当前剩余精确金额付款；账户、隐私和付款问题请邮件联系。',
  '当前不可付款；已到账、履约和退款恢复以记录为准。',
  '设备与并发无固定数值上限。',
  '退款或停止使用：请邮件提交订单号，核对原付款来源与消费截止后处理。结果未知时保留义务，不重复转账；不提供私钥或助记词。',
];
const _hant = [
  '用完為止；標準檔自動選線，無商業到期日。',
  '9.90 USDT基價另加0–0.99識別尾數；實際應付額全部計入現金本金，按消費及退款規則處理。',
  '資料暫不可用。請重新整理後核對，勿據舊地址轉帳。',
  '目前無法取得有效購買報價；既有訂單仍可恢復。',
  '我已閱讀條款，並同意實際應付額及消費、原路退款與停止規則。',
  '確認並建立付款單',
  '訂單',
  '重新整理記錄',
  '返回購買與歷史',
  '恢復同一次建單',
  '結果未知，先恢復同一次建單或開啟歷史記錄；請勿重複轉帳。',
  '記錄狀態',
  '實際本金',
  '已收款',
  '本次仍需付款',
  '付款視窗',
  '僅按本頁目前剩餘精確金額付款；帳戶、私隱和付款問題請郵件聯絡。',
  '目前不可付款；已到帳、履約和退款恢復以記錄為準。',
  '裝置與並行無固定數值上限。',
  '退款或停止使用：請郵件提交訂單號，核對原付款來源與消費截止後處理。結果未知時保留義務，不重複轉帳；不提供私鑰或助記詞。',
];
const _en = [
  'Until exhausted; Standard with automatic routing and no commercial expiry.',
  'Base 9.90 USDT plus a 0–0.99 identification suffix. The full amount is cash principal under usage and refund rules.',
  'Details unavailable. Refresh before transferring; do not use an old address.',
  'No valid purchase offer is available. Existing orders remain recoverable.',
  'I have read the terms and accept the actual amount, usage, original-source refund and stopping rules.',
  'Confirm and create invoice',
  'Order',
  'Refresh records',
  'Back to purchase and history',
  'Recover this purchase attempt',
  'Outcome unknown. Recover this attempt or open history before any further transfer.',
  'Recorded status',
  'Cash principal',
  'Received',
  'Still to pay',
  'Payment window',
  'Send only the exact current remaining amount. Email for account, privacy or payment questions.',
  'Payment unavailable. Check recorded funding, fulfillment and refund recovery.',
  'No fixed numeric device or concurrency limit.',
  'For a refund or stopping service, email your order ID. Original funding and final usage must be checked. Unknown outcomes retain obligations; do not repeat transfers or provide private keys or seed phrases.',
];
