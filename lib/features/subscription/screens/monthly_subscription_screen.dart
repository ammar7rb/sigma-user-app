import 'package:intl/intl.dart' show NumberFormat;
import 'package:flutter_sixvalley_ecommerce/common/basewidget/sigma_section.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_care_tokens.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_icons.dart';
import 'package:flutter_sixvalley_ecommerce/features/wallet/screens/customer_wallet_screen.dart';
import 'package:provider/provider.dart';
import 'package:flutter_sixvalley_ecommerce/features/profile/controllers/profile_contrroller.dart';
import 'dart:math';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/features/subscription/widgets/monthly_package_choices.dart';
import 'package:flutter_sixvalley_ecommerce/di_container.dart' as di;
import 'package:flutter_sixvalley_ecommerce/data/datasource/remote/dio/dio_client.dart';
import 'package:flutter_sixvalley_ecommerce/features/subscription/widgets/monthly_subscription_summary.dart';

class MonthlySubscriptionScreen extends StatefulWidget {
  const MonthlySubscriptionScreen({super.key});
  @override
  State<MonthlySubscriptionScreen> createState() =>
      _MonthlySubscriptionScreenState();
}

class _MonthlySubscriptionScreenState extends State<MonthlySubscriptionScreen>
    with WidgetsBindingObserver {
  final api = di.sl<DioClient>();
  Map<String, dynamic>? data;
  String? error;
  bool busy = false;
  late String requestKey;
  Map<String, dynamic>? pendingTransaction;
  final scrollController = ScrollController();
  Map<String, dynamic> get subscription =>
      Map<String, dynamic>.from(data?['subscription'] ?? {});
  Map<String, dynamic>? get open => subscription['open_payment'] is Map
      ? Map<String, dynamic>.from(subscription['open_payment'])
      : null;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    requestKey = newRequestKey();
    load();
  }

  String newRequestKey() {
    final random = Random.secure();
    final bytes = List.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 0x0f) | 0x40;
    bytes[8] = (bytes[8] & 0x3f) | 0x80;
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }

  @override
  void dispose() {
    scrollController.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !busy) load();
  }

  String failure(Object e) {
    if (e is DioException && e.response?.statusCode == 429) {
      return 'محاولات كثيرة. انتظر ${e.response?.headers.value('retry-after') ?? '60'} ثانية ثم أعد المحاولة.';
    }
    if (e is DioException &&
        (e.type == DioExceptionType.receiveTimeout ||
            e.type == DioExceptionType.connectionTimeout)) {
      return 'انتهت مهلة الاتصال. تحقق من حالة الدفع قبل إعادة المحاولة؛ لن يتكرر الخصم لنفس العملية.';
    }
    if (e is DioException && e.response?.data is Map) {
      final errors = e.response!.data['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        if (first is List && first.isNotEmpty) return '${first.first}';
      }
      final message = e.response!.data['message'];
      if (message is String &&
          message.isNotEmpty &&
          e.response!.statusCode != 500) {
        return message;
      }
    }
    return 'تعذر إتمام العملية. تحقق من الاتصال وأعد المحاولة.';
  }

  Future<void> load() async {
    try {
      final response = await api.get('/api/v1/customer/subscription');
      if (mounted) {
        setState(() {
          data = Map<String, dynamic>.from(response.data);
          error = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => error = failure(e));
    }
  }

  Future<void> act(Future<void> Function() action) async {
    if (busy) return;
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await action();
      await load();
      if (mounted) {
        await Provider.of<ProfileController>(context, listen: false)
            .getUserInfo(context);
      }
    } catch (e) {
      await load();
      if (mounted) {
        setState(() => error = failure(e));
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && scrollController.hasClients) {
            scrollController.jumpTo(0);
          }
        });
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> checkout({required int packageId, bool renew = false}) async {
    if (busy || pendingTransaction != null) return;
    final items = data?['packages'] as List? ?? [];
    final item = items.cast<Map>().where((p) => p['id'] == packageId).firstOrNull;
    if (item == null) return;
    final amount = double.tryParse(
      item[renew ? 'renewal_price' : 'package_price'].toString(),
    ) ?? 0;
    // Nothing is charged before the customer confirms the wallet payment.
    if (!await confirmWalletPayment(item, amount, renew) || !mounted) return;
    if (busy || pendingTransaction != null) return;
    pendingTransaction = {
      'request_key': requestKey,
      'operation': renew ? 'renew_limit' : 'purchase',
      'package_id': packageId,
      'quantity': 1,
      'quote_token': item['quote_token'],
      'expected_amount': amount.toStringAsFixed(3),
      'expected_subscription_id': subscription['active'] == true
          ? subscription['allowance']['subscription_id']
          : null,
      'expected_revision': subscription['limit_revision'] ?? 0,
    };
    await sendPending();
  }

  Future<void> enableAutoRenew() async {
    if (busy || pendingTransaction != null) return;
    var enabled = false;
    await act(() async {
      await api.post('/api/v1/customer/subscription/auto-renew',
          data: {'auto_renew': 1});
      enabled = true;
    });
    if (!enabled || !mounted) return;
    await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
                title: const Text('تم تفعيل التجديد التلقائي'),
                actions: [
                  FilledButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('حسنًا'))
                ]));
  }

  Future<void> openWallet() async {
    await Navigator.push(context,
        MaterialPageRoute(builder: (_) => const CustomerWalletScreen()));
    if (mounted) await load();
  }

  Future<bool> confirmWalletPayment(Map item, double amount, bool renew) async {
    final balance = double.tryParse('${data?['purchase_balance']}');
    final short = balance != null && balance < amount;
    final active = subscription['active'] == true;
    final allowance = subscription['allowance'] as Map?;
    final lower = active &&
        (double.tryParse('${item['purchase_limit']}') ?? 0) <
            (double.tryParse('${allowance?['base_limit']}') ?? 0);
    String money(double value) =>
        '${NumberFormat('#,##0.###', 'ar').format(value)} ج.م';
    final title = renew
        ? 'تجديد حد الباقة'
        : !active
            ? 'الاشتراك في الباقة'
            : lower
                ? 'الانتقال لباقة أقل'
                : 'ترقية الباقة';
    Widget line(String label, String value, [Color? color]) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(children: [
            Expanded(
                child: Text(label,
                    style: const TextStyle(color: SigmaCare.muted))),
            Text(value,
                style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: color ?? SigmaCare.ink)),
          ]),
        );
    final accepted = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
              title: Text(title),
              content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    line('الباقة', '${item['name']}'),
                    line('المبلغ', money(amount), SigmaCare.primary),
                    line('طريقة الدفع', 'رصيد المحفظة'),
                    if (balance != null) line('رصيدك الآن', money(balance)),
                    if (balance != null && !short)
                      line('رصيدك بعد الخصم', money(balance - amount)),
                    const SizedBox(height: 8),
                    Text(
                        short
                            ? 'رصيد المحفظة غير كافٍ. اشحن المحفظة ثم أعد المحاولة.'
                            : renew
                                ? 'يعود حد باقتك كاملًا ويبقى تاريخ الانتهاء كما هو.'
                                : lower
                                    ? 'تحل محل باقتك الحالية بحد ائتماني أقل، وتبدأ مدة جديدة 30 يومًا من الآن.'
                                    : 'تبدأ مدة جديدة 30 يومًا من الآن.',
                        style: TextStyle(
                            fontSize: 12.5,
                            color:
                                short ? SigmaCare.danger : SigmaCare.muted)),
                  ]),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: const Text('إلغاء')),
                FilledButton(
                    onPressed: () {
                      Navigator.pop(ctx, !short);
                      if (short) openWallet();
                    },
                    child: Text(short ? 'شحن المحفظة' : 'تأكيد الدفع')),
              ],
            ));
    return accepted == true;
  }

  Future<void> sendPending() async {
    if (busy || pendingTransaction == null) return;
    await act(() async {
      try {
        await api.post('/api/v1/customer/subscription/transact',
            data: pendingTransaction,
            options: Options(
                receiveTimeout: const Duration(seconds: 20),
                sendTimeout: const Duration(seconds: 20)));
        pendingTransaction = null;
        requestKey = newRequestKey();
      } on DioException catch (e) {
        final status = e.response?.statusCode;
        if (status != null &&
            status >= 400 &&
            status < 500 &&
            status != 408 &&
            status != 429) {
          pendingTransaction = null;
          requestKey = newRequestKey();
        }
        rethrow;
      }
    });
  }

  Widget walletCard() {
    final balance = double.tryParse('${data?['purchase_balance']}');
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
          color: SigmaCare.primaryLight,
          borderRadius: BorderRadius.circular(SigmaCare.radiusCard)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          const Icon(SigmaIcons.wallet2, color: SigmaCare.primary, size: 20),
          const SizedBox(width: 10),
          Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                const Text('رصيد المحفظة',
                    style: TextStyle(fontSize: 12, color: SigmaCare.muted)),
                if (balance != null)
                  Text(
                      '${NumberFormat('#,##0.###', 'ar').format(balance)} ج.م',
                      style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: SigmaCare.primary)),
              ])),
          TextButton(
              onPressed: busy ? null : openWallet,
              child: const Text('إيداع رصيد المحفظة')),
        ]),
      ]),
    );
  }

  static const _paymentStates = {
    'draft': 'لم يُرسل الدفع بعد',
    'pending_review': 'الدفع قيد المراجعة',
    'approved': 'تم اعتماد الدفع',
    'rejected': 'رُفض الدفع',
    'cancelled': 'ملغى'
  };

  @override
  Widget build(BuildContext context) {
    final payments =
        (data?['payments'] as Map?)?['data'] as List? ?? const [];
    return Scaffold(
        appBar: AppBar(title: const Text('الباقات'), centerTitle: true),
        body: RefreshIndicator(
            onRefresh: load,
            child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.all(16),
                children: [
                  if (error != null)
                    Semantics(
                        liveRegion: true,
                        child: Column(children: [
                          Text(error!,
                              style: TextStyle(
                                  color: Theme.of(context).colorScheme.error)),
                          TextButton(
                              onPressed: busy
                                  ? null
                                  : (pendingTransaction == null
                                      ? load
                                      : sendPending),
                              child: Text(pendingTransaction == null
                                  ? 'إعادة تحميل البيانات'
                                  : 'إعادة إرسال العملية نفسها'))
                        ])),
                  if (data == null && error == null)
                    const Padding(
                        padding: EdgeInsets.all(40),
                        child: Center(child: CircularProgressIndicator())),
                  if (data != null) ...[
                    walletCard(),
                    if (subscription['legacy_open_payment'] != null)
                      const Text(
                          'توجد عملية سابقة محفوظة في السجل. لا تُخصم تلقائيًا؛ تابع حالتها مع الإدارة.'),
                    if (subscription['active'] != true &&
                        data?['auto_renew_waiting'] == true)
                      const Padding(
                          padding: EdgeInsets.only(top: 12),
                          child: Text(
                              'التجديد التلقائي مفعّل. باقتك متوقفة، وبمجرد إيداع قيمتها في المحفظة تتجدد تلقائيًا.',
                              style: TextStyle(color: SigmaCare.warning))),
                    const SizedBox(height: 12),
                    MonthlySubscriptionSummary(
                        subscription: subscription,
                        busy: busy,
                        onCheckout: null),
                    if (data?['packages'] != null)
                      MonthlyPackageChoices(
                          data: data!,
                          busy: busy || pendingTransaction != null,
                          onAutoRenew: enableAutoRenew,
                          onRenew: (packageId) =>
                              checkout(packageId: packageId, renew: true),
                          onBuy: (packageId) =>
                              checkout(packageId: packageId)),
                    if (payments.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      SigmaSection(
                          title: 'سجل دفعات الاشتراك',
                          margin: EdgeInsets.zero,
                          children: [
                            for (final payment in payments)
                              SigmaMenuTile(
                                  icon: SigmaIcons.receipt,
                                  title:
                                      '${payment['terms_name'] ?? 'باقة'} · ${payment['quoted_amount']} ${payment['currency_code']}',
                                  subtitle:
                                      '${_paymentStates[payment['status']] ?? payment['status']} · \u2066#${payment['id']}\u2069${payment['review_note'] == null ? '' : '\n${payment['review_note']}'}'),
                          ]),
                    ],
                  ],
                ])));
  }
}
