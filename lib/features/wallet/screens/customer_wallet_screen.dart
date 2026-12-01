import 'package:flutter_sixvalley_ecommerce/common/basewidget/sigma_section.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_care_tokens.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_icons.dart';
import 'package:flutter_sixvalley_ecommerce/helper/sigma_date.dart';
import 'package:flutter_sixvalley_ecommerce/helper/egypt_phone_helper.dart';
import 'dart:math';
import 'package:flutter_sixvalley_ecommerce/features/subscription/screens/monthly_subscription_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/wallet/screens/customer_withdrawal_screen.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:flutter_sixvalley_ecommerce/di_container.dart' as di;
import 'package:flutter_sixvalley_ecommerce/data/datasource/remote/dio/dio_client.dart';
import 'package:flutter_sixvalley_ecommerce/features/splash/controllers/splash_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/offline_payment/widgets/transfer_recipient_card.dart';
import 'package:flutter_sixvalley_ecommerce/helper/price_converter.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';

/// The same restricted balances and review queue used by the customer website.
class CustomerWalletScreen extends StatefulWidget {
  final String initialWallet;
  const CustomerWalletScreen({super.key, this.initialWallet = 'purchase'});
  @override
  State<CustomerWalletScreen> createState() => _CustomerWalletScreenState();
}

class _CustomerWalletScreenState extends State<CustomerWalletScreen> {
  final DioClient api = di.sl<DioClient>();
  Map<String, dynamic>? data;
  String? error;
  int page = 1;
  int depositsPage = 1;
  String? entryType;
  String? fromDate;
  String? toDate;
  int loadVersion = 0;
  late String selectedWallet;
  String tr(String key) => getTranslated(key, context) ?? key;

  String entryLabel(Map item) {
    final type = item['entry_type'];
    if (type == 'increase') return tr('wallet_entry_other');
    final key = 'wallet_entry_$type';
    final label = tr(key);
    return label == key ? '${item['entry_label'] ?? item['transaction_type'] ?? ''}' : label;
  }

  String paymentLabel(dynamic method) {
    if (method == 'محفظة المنصة') return tr('wallet_balance');
    return method?.toString() ?? tr('wallet_not_recorded');
  }
  String money(dynamic value) =>
      PriceConverter.convertPrice(context, double.tryParse('$value') ?? 0);
  List<dynamic> list(dynamic value) => value is List ? value : const [];
  Map<String, dynamic> map(dynamic value) =>
      value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};
  List<dynamic> pagedItems(String key) => list(map(data?[key])['data']);

  @override
  void initState() {
    super.initState();
    selectedWallet = widget.initialWallet;
    load();
  }

  Future<void> load() async {
    final version = ++loadVersion;
    if (mounted) setState(() => error = null);
    try {
      final response =
          await api.get('/api/v1/customer/wallet/overview', queryParameters: {
        'entries_page': page,
        'deposits_page': depositsPage,
        if (entryType != null) 'entry_type': entryType,
        if (fromDate != null) 'from': fromDate,
        if (toDate != null) 'to': toDate
      });
      if (mounted && version == loadVersion) {
        setState(() {
          data = Map<String, dynamic>.from(response.data);
          error = null;
        });
      }
    } catch (_) {
      if (mounted && version == loadVersion) {
        setState(() => error = tr('wallet_load_failed'));
      }
    }
  }

  Future<void> pickStatementDate(bool start) async {
    final picked = await showDatePicker(
        context: context,
        initialDate: DateTime.now(),
        firstDate: DateTime(2020),
        lastDate: DateTime.now());
    if (picked == null || !mounted) return;
    final value =
        '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
    setState(() {
      if (start) {
        fromDate = value;
      } else {
        toDate = value;
      }
      page = 1;
    });
    await load();
  }

  Widget pagination(String key, bool deposits) {
    final current = deposits ? depositsPage : page;
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      TextButton(
          onPressed: current > 1
              ? () {
                  setState(() {
                    if (deposits) {
                      depositsPage--;
                    } else {
                      page--;
                    }
                  });
                  load();
                }
              : null,
          child: Text(tr('wallet_previous'))),
      Text('$current'),
      TextButton(
          onPressed: map(data![key])['next_page_url'] != null
              ? () {
                  setState(() {
                    if (deposits) {
                      depositsPage++;
                    } else {
                      page++;
                    }
                  });
                  load();
                }
              : null,
          child: Text(tr('wallet_next')))
    ]);
  }

  Future<void> deposit(String wallet) async {
    await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => CustomerDepositScreen(wallet: wallet, config: data!)));
    await load();
  }

  bool get _canDeposit =>
      data!['purchase_enabled'] == true &&
      (list(data!['offline_methods']).isNotEmpty ||
          list(data!['digital_methods']).isNotEmpty);

  BoxDecoration get _cardBox => BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(SigmaCare.radiusCard),
        border: Border.all(color: SigmaCare.subtleBorder),
      );

  /// Blue balance card with the two wallet actions.
  Widget balanceHero() => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [Color(0xFF0E2A63), SigmaCare.primary, Color(0xFF2E6BD6)],
            stops: [0, .55, 1],
          ),
          borderRadius: BorderRadius.circular(SigmaCare.radiusShelf),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            const Icon(SigmaIcons.wallet2, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(tr('purchase_wallet'),
                  style: TextStyle(
                      color: Colors.white.withValues(alpha: .85),
                      fontSize: 13)),
            ),
          ]),
          const SizedBox(height: 6),
          Text(money(data!['purchase_balance']),
              textAlign: TextAlign.start,
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(tr('purchase_wallet_only_notice'),
              style: TextStyle(
                  color: Colors.white.withValues(alpha: .75), fontSize: 12)),
          const SizedBox(height: 16),
          Row(children: [
            if (_canDeposit) ...[
              Expanded(
                child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: SigmaCare.primary,
                        minimumSize: const Size.fromHeight(44)),
                    onPressed: () => deposit('purchase'),
                    icon: const Icon(SigmaIcons.plusLg, size: 14),
                    label: Text(tr('wallet_make_deposit'),
                        maxLines: 1, overflow: TextOverflow.ellipsis)),
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: BorderSide(
                          color: Colors.white.withValues(alpha: .6)),
                      minimumSize: const Size.fromHeight(44)),
                  // Same as the website wallet: a «طلب سحب» entry.
                  onPressed: () async {
                    await Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => const CustomerWithdrawalScreen()));
                    await load();
                  },
                  icon: const Icon(SigmaIcons.cashCoin, size: 15),
                  label: const Text('طلب سحب', maxLines: 1)),
            ),
          ]),
        ]),
      );

  Widget packagesTile() {
    final subscription = map(data!['subscription']);
    final active = subscription['active'] == true;
    return SigmaSection(
        margin: const EdgeInsets.only(top: 12),
        children: [
          SigmaMenuTile(
              icon: SigmaIcons.calendarCheck,
              color: SigmaCare.success,
              title: tr('account_subscriptions'),
              subtitle: active
                  ? tr('package_days_left').replaceAll(
                      '{days}', '${subscription['remaining_days']}')
                  : tr('subscribe_or_renew'),
              onTap: () async {
                await Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => const MonthlySubscriptionScreen()));
                await load();
              }),
        ]);
  }

  Widget heading(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
        child: Text(text,
            style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: SigmaCare.ink)),
      );

  Widget empty(String text) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: _cardBox,
        child: Column(children: [
          const Icon(SigmaIcons.receipt, color: SigmaCare.border, size: 28),
          const SizedBox(height: 8),
          Text(text,
              textAlign: TextAlign.center,
              style: const TextStyle(color: SigmaCare.muted, fontSize: 13)),
        ]),
      );

  Widget _muted(String text) => Padding(
        padding: const EdgeInsets.only(top: 3),
        child: Text(text,
            style: const TextStyle(fontSize: 11.5, color: SigmaCare.muted)),
      );

  Widget _row(IconData icon, Color color, String title, String amount,
          List<Widget> details) =>
      Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: _cardBox,
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
                color: color.withValues(alpha: .10), shape: BoxShape.circle),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(width: 10),
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(
                  child: Text(title,
                      style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: SigmaCare.ink)),
                ),
                const SizedBox(width: 8),
                Text(amount,
                    style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: color)),
              ]),
              ...details,
            ]),
          ),
        ]),
      );

  Widget depositRow(Map item) {
    final status = '${item['status']}';
    final color = status == 'approved'
        ? SigmaCare.success
        : status == 'rejected'
            ? SigmaCare.danger
            : SigmaCare.warning;
    return _row(SigmaIcons.cashCoin, color, tr('wallet_status_$status'),
        money(item['amount']), [
      _muted(sigmaDate(item['created_at'])),
      if (item['review_note'] != null) _muted('${item['review_note']}'),
    ]);
  }

  Widget entryRow(Map item) {
    final debit = double.tryParse('${item['debit']}') ?? 0;
    final credit =
        double.tryParse('${item['credited_amount'] ?? item['credit']}') ?? 0;
    final out = debit > 0;
    final orders =
        list(item['orders']).map((o) => 'طلب #${o['order_id']}').join('، ');
    return _row(
        out ? Icons.north_east_rounded : Icons.south_west_rounded,
        out ? SigmaCare.danger : SigmaCare.success,
        '${entryLabel(item)}${item['package_name'] == null ? '' : ' · ${item['package_name']}'}',
        // The sign sits inside the same left-to-right run as the amount.
        '\u2066${out ? '-' : '+'}${money(out ? debit : credit).replaceAll(RegExp('[\u2066\u2069]'), '')}\u2069',
        [
          _muted(sigmaDate(item['created_at'])),
          _muted('${tr('purchase_wallet')}: ${money(item['balance'])}'),
          _muted(
              '${paymentLabel(item['payment_method'])} · ${item['reference_label'] ?? item['reference'] ?? item['transaction_id']}'),
          if (orders.isNotEmpty) _muted(orders),
          if (item['customer_note'] != null)
            _muted('ملاحظة الإدارة: ${item['customer_note']}'),
        ]);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: Text(tr('wallet_my_wallet')), centerTitle: true),
      body: RefreshIndicator(
          onRefresh: load,
          child: data == null
              ? ListView(children: [
                  const SizedBox(height: 80),
                  Center(
                      child: error == null
                          ? const CircularProgressIndicator()
                          : TextButton(onPressed: load, child: Text(error!)))
                ])
              : ListView(padding: const EdgeInsets.all(16), children: [
                  if (error != null) Text(error!),
                  balanceHero(),
                  packagesTile(),
                  heading(tr('wallet_deposit_history')),
                  for (final item in pagedItems('deposits'))
                    depositRow(item as Map),
                  if (pagedItems('deposits').isEmpty)
                    empty(tr('wallet_no_records'))
                  else
                    pagination('deposits', true),
                  heading(tr('wallet_statement')),
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                    decoration: _cardBox,
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          DropdownButtonFormField<String>(
                              initialValue: entryType,
                              isExpanded: true,
                              decoration: InputDecoration(
                                  labelText: tr('wallet_transaction_type')),
                              items: [
                                DropdownMenuItem(
                                    value: null,
                                    child: Text(tr('wallet_all_transactions'))),
                                for (final type in const [
                                  'deposit',
                                  'purchase',
                                  'subscription',
                                  'upgrade',
                                  'renew_limit',
                                  'refund',
                                  'adjustment',
                                ])
                                  DropdownMenuItem(
                                      value: type,
                                      child: Text(tr('wallet_entry_$type'))),
                              ],
                              onChanged: (value) {
                                setState(() {
                                  entryType = value;
                                  page = 1;
                                });
                                load();
                              }),
                          Wrap(spacing: 8, children: [
                            TextButton.icon(
                                onPressed: () => pickStatementDate(true),
                                icon: const Icon(SigmaIcons.calendarCheck,
                                    size: 14),
                                label:
                                    Text(fromDate ?? tr('wallet_date_from'))),
                            TextButton.icon(
                                onPressed: () => pickStatementDate(false),
                                icon: const Icon(SigmaIcons.calendarCheck,
                                    size: 14),
                                label: Text(toDate ?? tr('wallet_date_to'))),
                            if (fromDate != null || toDate != null)
                              TextButton(
                                  onPressed: () {
                                    setState(() {
                                      fromDate = null;
                                      toDate = null;
                                      page = 1;
                                    });
                                    load();
                                  },
                                  child: Text(tr('wallet_clear_dates')))
                          ]),
                        ]),
                  ),
                  for (final item in pagedItems('purchase_entries'))
                    entryRow(item as Map),
                  if (pagedItems('purchase_entries').isEmpty)
                    empty(tr('wallet_no_filtered_entries')),
                  pagination('purchase_entries', false),
                ])));
}

class CustomerDepositScreen extends StatefulWidget {
  final String wallet;
  final Map<String, dynamic> config;
  const CustomerDepositScreen(
      {super.key, required this.wallet, required this.config});
  @override
  State<CustomerDepositScreen> createState() => _CustomerDepositScreenState();
}

class _CustomerDepositScreenState extends State<CustomerDepositScreen> {
  final form = GlobalKey<FormState>();
  final amount = TextEditingController();
  final senderName = TextEditingController();
  final senderPhone = TextEditingController();
  final note = TextEditingController();
  final String requestKey = _uuid();
  String? channel;
  XFile? proof;
  bool busy = false;
  String? error;
  String tr(String key) => getTranslated(key, context) ?? key;
  static String _uuid() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 15) | 64;
    bytes[8] = (bytes[8] & 63) | 128;
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
  }

  Map? _methodFor(String selectedChannel) {
    final methods = (widget.config['offline_methods'] as List? ?? const [])
        .whereType<Map>()
        .toList();
    final explicit = methods.where((item) =>
        item['payment_channel']?.toString().trim().toLowerCase() ==
        selectedChannel);
    if (explicit.isNotEmpty) return explicit.first;
    return null;
  }

  Map? get transferMethod => channel == null ? null : _methodFor(channel!);

  @override
  void dispose() {
    amount.dispose();
    senderName.dispose();
    senderPhone.dispose();
    note.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (busy || !form.currentState!.validate()) return;
    if (transferMethod != null && proof == null) {
      setState(() => error = tr('wallet_proof_required'));
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final api = di.sl<DioClient>();
      final currency = context.read<SplashController>().myCurrency!.code;
      if (transferMethod != null) {
        final bytes = await proof!.readAsBytes();
        if (bytes.length > 5 * 1024 * 1024) throw StateError('proof_size');
        await api.post('/api/v1/customer/wallet/deposits',
            data: FormData.fromMap({
              'wallet_type': widget.wallet,
              'amount': amount.text.trim(),
              'currency_code': currency,
              'method_id': transferMethod!['id'],
              'request_key': requestKey,
              'transfer_schema': 'sender_v2',
              'sender_phone': EgyptPhoneHelper.normalizeLocal(senderPhone.text),
              'sender_name': senderName.text.trim(),
              'method_information[sender_name]': senderName.text.trim(),
              'method_information[sender_wallet_or_phone]':
                  senderPhone.text.trim(),
              if (note.text.trim().isNotEmpty) 'payment_note': note.text.trim(),
              'payment_proof':
                  MultipartFile.fromBytes(bytes, filename: proof!.name),
            }));
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(tr('wallet_deposit_pending'))));
        Navigator.of(context).pop();
      }
    } catch (exception) {
      if (mounted) {
        setState(() {
          final response =
              exception is DioException ? exception.response?.data : null;
          error = response is Map && response['message'] is String
              ? response['message']
              : tr('wallet_deposit_failed');
        });
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: Text(tr('wallet_make_deposit'))),
      body: Form(
          key: form,
          child: ListView(padding: const EdgeInsets.all(20), children: [
            Text(tr('${widget.wallet}_wallet'),
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            Text(tr('${widget.wallet}_wallet_only_notice')),
            const SizedBox(height: 20),
            TextFormField(
                controller: amount,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration:
                    InputDecoration(labelText: tr('wallet_deposit_amount')),
                validator: (value) {
                  final number = double.tryParse(value ?? '');
                  return number != null && number.isFinite && number > 0
                      ? null
                      : tr('wallet_invalid_amount');
                }),
            const SizedBox(height: 20),
            if (_methodFor('wallet') != null || _methodFor('instapay') != null)
              Row(children: [
                if (_methodFor('wallet') != null)
                  Expanded(
                      child: _CustomerTransferChoice(
                    icon: Icons.account_balance_wallet_outlined,
                    title: tr('electronic_wallet_payment'),
                    selected: channel == 'wallet',
                    onTap: busy
                        ? null
                        : () => setState(() {
                              channel = 'wallet';
                              senderPhone.clear();
                              proof = null;
                            }),
                  )),
                if (_methodFor('wallet') != null &&
                    _methodFor('instapay') != null)
                  const SizedBox(width: 10),
                if (_methodFor('instapay') != null)
                  Expanded(
                      child: _CustomerTransferChoice(
                    icon: Icons.account_balance_rounded,
                    title: tr('instapay_payment'),
                    selected: channel == 'instapay',
                    onTap: busy
                        ? null
                        : () => setState(() {
                              channel = 'instapay';
                              senderPhone.clear();
                              proof = null;
                            }),
                  )),
              ]),
            if (_methodFor('wallet') == null && _methodFor('instapay') == null)
              Text(tr('wallet_payment_method_unavailable')),
            if (transferMethod != null) ...[
              const SizedBox(height: 16),
              TransferRecipientCard(
                channel: channel!,
                details: [
                  for (final field
                      in (transferMethod!['method_fields'] as List? ?? const [])
                          .whereType<Map>())
                    TransferRecipientDetail('${field['input_name'] ?? ''}',
                        '${field['input_data'] ?? ''}'),
                ],
              ),
              const SizedBox(height: 12),
              TextFormField(
                  controller: senderName,
                  maxLength: 100,
                  decoration: InputDecoration(
                      counterText: '',
                      labelText: 'اسم المحوّل (اختياري)',
                      hintText: tr('transfer_sender_full_name_hint'))),
              TextFormField(
                  controller: note,
                  maxLength: 1000,
                  maxLines: 3,
                  decoration: InputDecoration(
                      counterText: '', labelText: tr('wallet_deposit_note'))),
              TextFormField(
                  controller: senderPhone,
                  keyboardType: TextInputType.phone, inputFormatters: EgyptPhoneHelper.inputFormatters,
                  maxLength: 11,
                  decoration: InputDecoration(
                      counterText: '',
                      labelText: 'الرقم الذي حولت منه',
                      hintText: tr(channel == 'instapay'
                          ? 'transfer_sender_instapay_hint'
                          : 'transfer_sender_wallet_hint')),
                  validator: (value) =>
                      EgyptPhoneHelper.isValidLocal(value ?? '')
                          ? null
                          : 'أدخل رقم موبايل مصري صحيحًا من 11 رقمًا.'),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                  onPressed: busy
                      ? null
                      : () async {
                          final selected = await ImagePicker()
                              .pickImage(source: ImageSource.gallery);
                          if (mounted && selected != null) {
                            final extension =
                                selected.name.split('.').last.toLowerCase();
                            if (!const ['jpg', 'jpeg', 'png', 'webp']
                                .contains(extension)) {
                              setState(() =>
                                  error = tr('wallet_proof_invalid_format'));
                              return;
                            }
                            final length = await selected.length();
                            if (!mounted) return;
                            if (length > 5 * 1024 * 1024) {
                              setState(
                                  () => error = tr('wallet_proof_too_large'));
                              return;
                            }
                            setState(() {
                              proof = selected;
                              error = null;
                            });
                          }
                        },
                  icon: const Icon(Icons.upload_file_outlined),
                  label: Text(proof?.name ?? tr('wallet_upload_proof'))),
              Text(tr('wallet_deposit_review_notice')),
            ],
            if (channel != null && transferMethod == null)
              Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(tr('wallet_payment_method_unavailable'),
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.error))),
            if (error != null)
              Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(error!,
                      style: TextStyle(
                          color: Theme.of(context).colorScheme.error))),
            const SizedBox(height: 24),
            FilledButton(
                onPressed: busy
                    ? null
                    : () {
                        if (transferMethod == null) {
                          setState(() => error = channel == null
                              ? tr('wallet_select_payment_method')
                              : tr('wallet_payment_method_unavailable'));
                          return;
                        }
                        submit();
                      },
                child: busy
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : Text(tr('proceed'))),
          ])));
}

class _CustomerTransferChoice extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool selected;
  final VoidCallback? onTap;
  const _CustomerTransferChoice(
      {required this.icon,
      required this.title,
      required this.selected,
      required this.onTap});

  @override
  Widget build(BuildContext context) => Material(
        color: selected
            ? Theme.of(context).primaryColor.withValues(alpha: .09)
            : Theme.of(context).cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
              color: selected
                  ? Theme.of(context).primaryColor
                  : Theme.of(context).dividerColor),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: SizedBox(
            height: 154,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                            color: Theme.of(context)
                                .primaryColor
                                .withValues(alpha: .10),
                            borderRadius: BorderRadius.circular(12)),
                        child: Icon(icon,
                            size: 25, color: Theme.of(context).primaryColor)),
                    const SizedBox(height: 8),
                    Text(title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Icon(
                        selected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_off,
                        size: 20),
                  ]),
            ),
          ),
        ),
      );
}
