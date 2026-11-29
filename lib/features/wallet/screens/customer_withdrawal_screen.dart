import 'dart:math';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_care_tokens.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/data/datasource/remote/dio/dio_client.dart';
import 'package:flutter_sixvalley_ecommerce/di_container.dart' as di;
import 'package:flutter_sixvalley_ecommerce/helper/egypt_phone_helper.dart';
import 'package:flutter_sixvalley_ecommerce/helper/price_converter.dart';

/// Same as the website's «سحب رصيد المحفظة»: payout methods the administration
/// approves first, then a withdrawal to one of them, paid within the set days.
class CustomerWithdrawalScreen extends StatefulWidget {
  const CustomerWithdrawalScreen({super.key});
  @override
  State<CustomerWithdrawalScreen> createState() => _CustomerWithdrawalScreenState();
}

class _CustomerWithdrawalScreenState extends State<CustomerWithdrawalScreen> {
  final DioClient api = di.sl<DioClient>();
  final amount = TextEditingController();
  final form = GlobalKey<FormState>();
  Map<String, dynamic>? data;
  String? error, notice;
  bool busy = false, acknowledged = false;
  int? methodId;
  String requestKey = _uuid();

  static String _uuid() {
    final r = Random.secure();
    final b = List<int>.generate(16, (_) => r.nextInt(256));
    b[6] = (b[6] & 0x0f) | 0x40;
    b[8] = (b[8] & 0x3f) | 0x80;
    final h = b.map((e) => e.toRadixString(16).padLeft(2, '0')).join();
    return '${h.substring(0, 8)}-${h.substring(8, 12)}-${h.substring(12, 16)}-${h.substring(16, 20)}-${h.substring(20)}';
  }

  String money(dynamic value) => PriceConverter.convertPrice(context, double.tryParse('$value') ?? 0);
  List<Map<String, dynamic>> listOf(dynamic value) =>
      value is List ? value.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList() : [];
  List<Map<String, dynamic>> get methods => listOf(data?['payoutMethods']);
  List<Map<String, dynamic>> get approved => methods.where((m) => m['status'] == 'approved').toList();
  double get fee => (double.tryParse('${data?['feePercent'] ?? 0}') ?? 0);

  String messageOf(Object exception, String fallback) {
    final body = exception is DioException ? exception.response?.data : null;
    if (body is Map) {
      final errors = body['errors'];
      if (errors is Map && errors.isNotEmpty) {
        final first = errors.values.first;
        if (first is List && first.isNotEmpty) return '${first.first}';
      }
      if (body['message'] is String) return body['message'];
    }
    return fallback;
  }

  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void dispose() {
    amount.dispose();
    super.dispose();
  }

  Future<void> load() async {
    try {
      final response = await api.get('/api/v1/customer/wallet/withdrawals');
      if (!mounted) return;
      setState(() {
        data = Map<String, dynamic>.from(response.data);
        error = null;
        if (methodId == null || !approved.any((m) => m['id'] == methodId)) {
          methodId = approved.isEmpty ? null : approved.first['id'] as int?;
        }
      });
    } catch (e) {
      if (mounted) setState(() => error = messageOf(e, 'تعذر تحميل بيانات السحب. اسحب لتحديث الصفحة.'));
    }
  }

  Future<void> submit() async {
    if (busy || !(form.currentState?.validate() ?? false)) return;
    if (!acknowledged) {
      setState(() => error = 'وافق على حجز المبلغ وخصم رسوم السحب الأول.');
      return;
    }
    setState(() { busy = true; error = null; });
    try {
      await api.post('/api/v1/customer/wallet/withdrawals', data: {
        'amount': amount.text.trim(),
        'currency_code': 'EGP',
        'expected_fee_percent': fee,
        'request_key': requestKey,
        'acknowledge': 1,
        'payout_method_id': methodId,
      });
      if (!mounted) return;
      amount.clear();
      acknowledged = false;
      requestKey = _uuid();
      notice = 'تم تقديم طلب السحب للمراجعة.';
      await load();
    } catch (e) {
      if (mounted) setState(() => error = messageOf(e, 'تعذر تقديم طلب السحب.'));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> removeMethod(Map<String, dynamic> method) async {
    final ok = await showDialog<bool>(
        context: context,
        builder: (dialog) => AlertDialog(
              title: const Text('مسح طريقة الاستلام؟'),
              content: Text('${method['summary']}'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(dialog, false), child: const Text('رجوع')),
                FilledButton(onPressed: () => Navigator.pop(dialog, true), child: const Text('مسح')),
              ],
            ));
    if (ok != true) return;
    try {
      await api.delete('/api/v1/customer/wallet/payout-methods/${method['id']}');
      await load();
    } catch (e) {
      if (mounted) setState(() => error = messageOf(e, 'تعذر مسح طريقة الاستلام.'));
    }
  }

  Future<void> addMethod() async {
    final added = await Navigator.of(context).push<bool>(MaterialPageRoute(
        builder: (_) => _AddPayoutMethodScreen(
            types: Map<String, dynamic>.from(data?['payoutTypes'] as Map? ?? {}))));
    if (added == true) {
      notice = 'اتضافت طريقة الاستلام، والإدارة هتراجعها وتعتمدها.';
      await load();
    }
  }

  Widget statusChip(String? status) {
    final (label, color) = switch (status) {
      'approved' => ('معتمدة', SigmaCare.success),
      'rejected' => ('مرفوضة', SigmaCare.danger),
      _ => ('الإدارة بتراجعها', SigmaCare.warning),
    };
    return Chip(label: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w700)), visualDensity: VisualDensity.compact);
  }

  @override
  Widget build(BuildContext context) {
    final withdrawals = listOf((data?['withdrawals'] as Map?)?['data']);
    final days = data?['withdrawalDays'] ?? 3;
    final value = double.tryParse(amount.text.trim()) ?? 0;
    final feeAmount = (value * fee / 100 * 100).round() / 100;
    const statusNames = {
      'pending': 'بانتظار المراجعة',
      'approved': 'معتمد — هيتحوّل في ميعاده',
      'rejected': 'مرفوض ورجع لمحفظتك',
      'completed': 'اتحوّل',
    };
    return Scaffold(
      appBar: AppBar(title: const Text('سحب رصيد المحفظة')),
      body: data == null
          ? Center(child: error == null ? const CircularProgressIndicator() : TextButton(onPressed: load, child: Text(error!)))
          : RefreshIndicator(
              onRefresh: load,
              child: ListView(padding: const EdgeInsets.all(16), children: [
                Text('الرصيد المتاح للسحب ${money(data!['balance'])}',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text('رسوم السحب $fee%، والصافي بيتحوّل لك خلال $days يوم من اعتماد الإدارة.'),
                if (notice != null) Padding(padding: const EdgeInsets.only(top: 12), child: MaterialBanner(content: Text(notice!), actions: [TextButton(onPressed: () => setState(() => notice = null), child: const Text('تمام'))])),
                if (error != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(error!, style: TextStyle(color: Theme.of(context).colorScheme.error))),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Form(
                      key: form,
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        Text('طلب سحب', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 10),
                        if (approved.isEmpty)
                          const Text('عشان تطلب سحب، ضيف طريقة استلام (رقم محفظة أو InstaPay أو حساب بنكي) واستنى الإدارة تعتمدها.')
                        else ...[
                          DropdownButtonFormField<int>(
                            initialValue: methodId,
                            decoration: const InputDecoration(labelText: 'هتستلم على', border: OutlineInputBorder()),
                            items: [for (final m in approved) DropdownMenuItem(value: m['id'] as int, child: Text('${m['summary']}', overflow: TextOverflow.ellipsis))],
                            onChanged: (v) => setState(() => methodId = v),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: amount,
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            decoration: const InputDecoration(labelText: 'المبلغ', border: OutlineInputBorder()),
                            onChanged: (_) => setState(() {}),
                            validator: (v) => (double.tryParse((v ?? '').trim()) ?? 0) <= 0 ? 'اكتب المبلغ' : null,
                          ),
                          const SizedBox(height: 8),
                          Text('رسوم السحب ${money(feeAmount)}، وهيوصلك ${money(value - feeAmount)}'),
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            value: acknowledged,
                            onChanged: (v) => setState(() => acknowledged = v ?? false),
                            title: const Text('موافق إن المبلغ يتحجز من محفظتي وتتخصم رسوم السحب الموضحة.'),
                          ),
                          FilledButton(onPressed: busy ? null : submit, child: busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('طلب السحب')),
                        ],
                      ]),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      Text('طرق الاستلام', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                      if (methods.isEmpty) const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: Text('لسه ماضفتش طريقة استلام.')),
                      for (final m in methods)
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text('${m['summary']}'),
                          subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            statusChip(m['status'] as String?),
                            if (m['status'] == 'rejected' && m['review_note'] != null) Text('السبب: ${m['review_note']}'),
                          ]),
                          trailing: IconButton(tooltip: 'مسح', icon: const Icon(Icons.delete_outline), onPressed: () => removeMethod(m)),
                        ),
                      OutlinedButton.icon(onPressed: addMethod, icon: const Icon(Icons.add), label: const Text('إضافة طريقة استلام')),
                    ]),
                  ),
                ),
                const SizedBox(height: 12),
                Text('طلبات السحب', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                if (withdrawals.isEmpty) const Padding(padding: EdgeInsets.all(12), child: Text('مفيش طلبات سحب لسه.')),
                for (final w in withdrawals)
                  Card(
                    child: ListTile(
                      title: Text('طلب #${w['id']} · ${statusNames[w['status']] ?? w['status']}'),
                      subtitle: Text([
                        'المبلغ ${money(w['amount'])} · رسوم ${money(w['fee_amount'])} · الصافي ${money(w['net_amount'])}',
                        if (w['status'] == 'approved' && w['due_at'] != null) 'هيتحوّل يوم ${'${w['due_at']}'.split(' ').first}',
                        if (w['reference'] != null) 'رقم التحويل ${w['reference']}',
                        if (w['admin_note'] != null) '${w['admin_note']}',
                      ].join('\n')),
                    ),
                  ),
              ]),
            ),
    );
  }
}

class _AddPayoutMethodScreen extends StatefulWidget {
  final Map<String, dynamic> types;
  const _AddPayoutMethodScreen({required this.types});
  @override
  State<_AddPayoutMethodScreen> createState() => _AddPayoutMethodScreenState();
}

class _AddPayoutMethodScreenState extends State<_AddPayoutMethodScreen> {
  final DioClient api = di.sl<DioClient>();
  final form = GlobalKey<FormState>();
  final holder = TextEditingController(), phone = TextEditingController(), address = TextEditingController(),
      bank = TextEditingController(), account = TextEditingController(), iban = TextEditingController();
  late String type = widget.types.isEmpty ? 'mobile_wallet' : widget.types.keys.first;
  bool busy = false;
  String? error;

  @override
  void dispose() {
    for (final c in [holder, phone, address, bank, account, iban]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> save() async {
    if (busy || !(form.currentState?.validate() ?? false)) return;
    setState(() { busy = true; error = null; });
    try {
      await api.post('/api/v1/customer/wallet/payout-methods', data: {
        'type': type,
        'holder_name': holder.text.trim(),
        if (type == 'mobile_wallet') 'phone': EgyptPhoneHelper.normalizeLocal(phone.text),
        if (type == 'instapay') 'address': address.text.trim(),
        if (type == 'bank') ...{'bank_name': bank.text.trim(), 'account_number': account.text.trim(), if (iban.text.trim().isNotEmpty) 'iban': iban.text.trim()},
      });
      if (mounted) Navigator.of(context).pop(true);
    } catch (e) {
      final body = e is DioException ? e.response?.data : null;
      String message = 'تعذر إضافة طريقة الاستلام.';
      if (body is Map) {
        final errors = body['errors'];
        if (errors is Map && errors.isNotEmpty && errors.values.first is List) {
          message = '${(errors.values.first as List).first}';
        } else if (body['message'] is String) {
          message = body['message'];
        }
      }
      if (mounted) setState(() => error = message);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Widget field(TextEditingController c, String label, {TextInputType? keyboard, bool required = true, int max = 120}) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
          controller: c,
          keyboardType: keyboard,
          maxLength: max,
          decoration: InputDecoration(labelText: label, counterText: '', border: const OutlineInputBorder()),
          validator: (v) => required && (v ?? '').trim().isEmpty ? 'مطلوب' : null));

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('إضافة طريقة استلام')),
        body: Form(
          key: form,
          child: ListView(padding: const EdgeInsets.all(16), children: [
            DropdownButtonFormField<String>(
              initialValue: type,
              decoration: const InputDecoration(labelText: 'النوع', border: OutlineInputBorder()),
              items: [
                for (final entry in (widget.types.isEmpty ? {'mobile_wallet': 'محفظة إلكترونية', 'instapay': 'InstaPay', 'bank': 'حساب بنكي'} : widget.types).entries)
                  DropdownMenuItem(value: '${entry.key}', child: Text('${entry.value}'))
              ],
              onChanged: (v) => setState(() => type = v ?? type),
            ),
            const SizedBox(height: 12),
            field(holder, 'اسم صاحب الحساب', max: 150),
            if (type == 'mobile_wallet') field(phone, 'رقم المحفظة (11 رقم)', keyboard: TextInputType.phone, max: 11),
            if (type == 'instapay') field(address, 'رقم InstaPay أو العنوان (name@instapay)', max: 80),
            if (type == 'bank') ...[
              field(bank, 'اسم البنك'),
              field(account, 'رقم الحساب', keyboard: TextInputType.number, max: 40),
              field(iban, 'IBAN (اختياري)', required: false, max: 40),
            ],
            const Text('الإدارة هتراجع البيانات وتعتمدها، وهيوصلك إشعار.'),
            if (error != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(error!, style: TextStyle(color: Theme.of(context).colorScheme.error))),
            const SizedBox(height: 16),
            FilledButton(onPressed: busy ? null : save, child: busy ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('إضافة')),
          ]),
        ),
      );
}
