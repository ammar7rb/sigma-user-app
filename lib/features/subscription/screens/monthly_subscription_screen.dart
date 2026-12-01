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

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('الباقات الشهرية')),
      body: RefreshIndicator(
          onRefresh: load,
          child: ListView(
              controller: scrollController,
              padding: const EdgeInsets.all(20),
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
                  Text(
                      'تُخصم معاملات الباقات مباشرة من رصيد محفظة المنصة وتُفعّل فورًا.'),
                  if (subscription['active'] == true)
                    const Text(
                        'الترقية بسعر الباقة الأعلى كاملًا، مع الحفاظ على تاريخ انتهاء الاشتراك الحالي.'),
                  TextButton.icon(
                      onPressed: busy
                          ? null
                          : () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      const CustomerWalletScreen())),
                      icon: const Icon(Icons.account_balance_wallet_outlined),
                      label: const Text('شحن محفظة المنصة')),
                  if (subscription['legacy_open_payment'] != null)
                    const Text(
                        'توجد عملية سابقة محفوظة في السجل. لا تُخصم تلقائيًا؛ تابع حالتها مع الإدارة.'),
                  MonthlySubscriptionSummary(
                      subscription: subscription, busy: busy, onCheckout: null),
                  if (data?['packages'] != null)
                    MonthlyPackageChoices(
                        data: data!,
                        busy: busy || pendingTransaction != null,
                        onRenew: (packageId) =>
                            checkout(packageId: packageId, renew: true),
                        onBuy: (packageId) => checkout(packageId: packageId)),
                  const SizedBox(height: 32),
                  Text('سجل دفعات الاشتراك',
                      style: Theme.of(context).textTheme.titleLarge),
                  for (final payment
                      in (data!['payments'] as Map?)?['data'] as List? ?? [])
                    ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                            '${payment['quoted_amount']} ${payment['currency_code']}'),
                        subtitle: Text('${{
                          'draft': 'لم يُرسل الدفع بعد',
                          'pending_review': 'الدفع قيد المراجعة',
                          'approved': 'تم اعتماد الدفع',
                          'rejected': 'رُفض الدفع',
                          'cancelled': 'ملغى'
                        }[payment['status']]}${payment['review_note'] == null ? '' : '\n${payment['review_note']}'}'),
                        trailing: Text('#${payment['id']}')),
                ],
              ])));
}
