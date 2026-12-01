import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_care_tokens.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_icons.dart';
import 'package:intl/intl.dart';

/// The package cards. Everything is paid from the wallet balance: subscribe,
/// upgrade or move to a lower package, turn on automatic renewal for the current package, or renew only its
/// credit limit (own price, same end date). There is no limit purchase.
class MonthlyPackageChoices extends StatefulWidget {
  final Map<String, dynamic> data;
  final bool busy;
  final void Function(int packageId) onBuy;
  final void Function(int packageId)? onRenew;
  final VoidCallback? onAutoRenew;
  const MonthlyPackageChoices(
      {super.key,
      required this.data,
      required this.busy,
      required this.onBuy,
      this.onRenew,
      this.onAutoRenew});
  @override
  State<MonthlyPackageChoices> createState() => _MonthlyPackageChoicesState();
}

class _MonthlyPackageChoicesState extends State<MonthlyPackageChoices> {
  double number(dynamic value) => double.tryParse('$value') ?? 0;
  String money(dynamic value) =>
      NumberFormat('#,##0.###', 'ar').format(number(value));

  Widget _fact(IconData icon, String label, String value) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Row(children: [
          Icon(icon, size: 15, color: SigmaCare.primary),
          const SizedBox(width: 8),
          Expanded(
              child: Text(label,
                  style:
                      const TextStyle(fontSize: 12.5, color: SigmaCare.muted))),
          Text(value,
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: SigmaCare.ink)),
        ]),
      );

  ButtonStyle get _buttonShape => ButtonStyle(
        minimumSize: WidgetStateProperty.all(const Size.fromHeight(46)),
        shape: WidgetStateProperty.all(RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(SigmaCare.radiusControl))),
      );

  @override
  Widget build(BuildContext context) {
    final sub = widget.data['subscription'] as Map? ?? {};
    final allowance = sub['allowance'] as Map? ?? {};
    final active = sub['active'] == true;
    final pending = sub['open_payment'] as Map?;
    final locked = widget.busy;
    final packages = widget.data['packages'] as List? ?? [];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Padding(
        padding: EdgeInsets.only(top: 20),
        child: Text('اختر الباقة',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: SigmaCare.ink)),
      ),
      if (packages.isEmpty)
        const Padding(
            padding: EdgeInsets.all(24),
            child: Text('لا توجد باقات متاحة حاليًا.')),
      for (int i = 0; i < packages.length; i++)
        Builder(builder: (_) {
          final p = packages[i] as Map;
          final current = active && sub['package_id'] == p['id'];
          final selected = pending?['package_id'] == p['id'];
          final title = current
              ? (sub['package_name'] ?? p['name'])
              : selected
                  ? pending!['terms_name']
                  : p['name'];
          final price = current
              ? allowance['package_price']
              : selected
                  ? pending!['quoted_amount']
                  : p['package_price'];
          final capacity = current
              ? allowance['base_limit']
              : selected
                  ? pending!['granted_allowance']
                  : p['purchase_limit'];
          // Like the website, any other package can be taken, also a lower one.
          // The server refuses a package without a price.
          final eligible = number(p['package_price']) > 0;
          final upgrade = active &&
              number(p['purchase_limit']) > number(allowance['base_limit']);
          final description = '${p['description'] ?? ''}'.trim();
          return Container(
              margin: const EdgeInsets.only(top: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                  color: SigmaCare.surface,
                  border: Border.all(
                      color: current
                          ? SigmaCare.success
                          : selected
                              ? SigmaCare.primary
                              : SigmaCare.subtleBorder,
                      width: current || selected ? 1.6 : 1),
                  borderRadius: BorderRadius.circular(SigmaCare.radiusShelf)),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(children: [
                      Expanded(
                          child: Text('$title',
                              style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: SigmaCare.ink))),
                      if (current || selected)
                        Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                                color: current
                                    ? const Color(0xFFE4F4EA)
                                    : SigmaCare.primaryLight,
                                borderRadius: BorderRadius.circular(
                                    SigmaCare.radiusPill)),
                            child: Text(
                                current ? 'الباقة الحالية' : 'مختارة',
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: current
                                        ? SigmaCare.success
                                        : SigmaCare.primary))),
                    ]),
                    if (description.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text(description,
                            style: const TextStyle(
                                fontSize: 12.5, color: SigmaCare.muted)),
                      ),
                    const SizedBox(height: 8),
                    Text('${money(price)} ج.م',
                        style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: SigmaCare.primary)),
                    _fact(SigmaIcons.creditCard2Front, 'الحد الائتماني',
                        '${money(capacity)} ج.م'),
                    _fact(SigmaIcons.calendarCheck, 'مدة الاشتراك الجديد',
                        '30 يومًا'),
                    const SizedBox(height: 14),
                    if (!current && eligible)
                      FilledButton.icon(
                          style: _buttonShape,
                          onPressed: locked
                              ? null
                              : () => widget.onBuy(p['id'] as int),
                          icon: const Icon(SigmaIcons.wallet2, size: 16),
                          label: Text(upgrade
                              ? 'ترقية من رصيد المحفظة'
                              : 'اشتراك من رصيد المحفظة'))
                    else if (current) ...[
                      if (widget.data['auto_renew_enabled'] == true)
                        FilledButton.icon(
                            style: _buttonShape,
                            onPressed: null,
                            icon: const Icon(SigmaIcons.checkCircleFill, size: 16),
                            label: const Text('التجديد التلقائي مفعّل'))
                      else
                        FilledButton.icon(
                            style: _buttonShape,
                            onPressed: locked ? null : widget.onAutoRenew,
                            icon: const Icon(SigmaIcons.arrowRepeat, size: 16),
                            label: const Text('تجديد تلقائي')),
                      const SizedBox(height: 8),
                      OutlinedButton(
                          style: _buttonShape,
                          onPressed: locked ||
                                  widget.onRenew == null ||
                                  number(p['renewal_price']) <= 0
                              ? null
                              : () => widget.onRenew!(p['id'] as int),
                          child: Text(number(p['renewal_price']) > 0
                              ? 'تجديد الحد الائتماني بـ${money(p['renewal_price'])} ج.م'
                              : 'رسوم تجديد الحد لم تُحدد بعد')),
                      const SizedBox(height: 6),
                      const Text(
                          'تجديد الحد يعيد حد باقتك كما هو، ويبقى تاريخ الانتهاء دون تغيير.',
                          textAlign: TextAlign.center,
                          style:
                              TextStyle(fontSize: 11.5, color: SigmaCare.muted)),
                    ] else
                      const Text('باقة غير متاحة للاشتراك',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 12.5, color: SigmaCare.muted)),
                  ]));
        }),
    ]);
  }
}
