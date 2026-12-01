import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_care_tokens.dart';
import 'dart:async';
import 'package:flutter_sixvalley_ecommerce/features/profile/controllers/profile_contrroller.dart';
import 'package:provider/provider.dart';
import 'package:flutter_sixvalley_ecommerce/di_container.dart' as di;
import 'package:flutter_sixvalley_ecommerce/data/datasource/remote/dio/dio_client.dart';
import 'package:flutter_sixvalley_ecommerce/features/cart/controllers/cart_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/subscription/screens/monthly_subscription_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/controllers/auth_controller.dart';

String _creditAdvice(BuildContext context, double amount) {
  final available = getTranslated('credit_available', context);
  final currency = getTranslated('currency_egp', context);
  final advice = getTranslated('credit_advice', context);
  return '$available ${amount.toStringAsFixed(2)} $currency. $advice';
}

Future<bool> validateCustomerCartLimit(
    BuildContext context, double amount) async {
  try {
    final loggedIn =
        Provider.of<AuthController>(context, listen: false).isLoggedIn();
    if (!loggedIn) return true;
    final response =
        await di.sl<DioClient>().get('/api/v1/customer/purchasing-limit');
    final limit = response.data['limit'] as Map?;
    final eligibility = response.data['eligibility'] as Map?;
    if (limit?['unlimited_initial_checkout'] == true &&
        eligibility?['can_checkout'] == true) {
      return true;
    }
    final available =
        loggedIn ? double.tryParse('${limit?['available_limit']}') ?? 0 : 0.0;
    final reserved = double.tryParse('${limit?['cart_reserved_amount']}') ?? 0;
    final insufficient = limit?['unlimited_initial_checkout'] != true &&
        amount - reserved > available;
    if (!insufficient && (!loggedIn || eligibility?['can_checkout'] == true)) {
      return true;
    }
    if (!context.mounted) return false;
    final creditAdvice = _creditAdvice(context, available);
    await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
                title: Text(insufficient
                    ? getTranslated('credit_insufficient', context)!
                    : getTranslated('credit_requirements', context)!),
                content: Text(insufficient
                    ? creditAdvice
                    : eligibility?['message']?.toString() ?? getTranslated('credit_requirements_hint', context)!),
                actions: [
                  TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: Text(getTranslated('credit_return_to_cart', context)!)),
                  FilledButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) =>
                                    const MonthlySubscriptionScreen()));
                      },
                      child: Text(getTranslated('credit_renew_or_upgrade', context)!))
                ]));
    return false;
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(getTranslated('credit_check_failed', context)!)));
    }
    return false;
  }
}

class CreditLimitStrip extends StatefulWidget {
  final bool cart;
  final bool profile;
  const CreditLimitStrip({super.key, this.cart = false, this.profile = false});
  @override
  State<CreditLimitStrip> createState() => _CreditLimitStripState();
}

class _CreditLimitStripState extends State<CreditLimitStrip>
    with WidgetsBindingObserver {
  Timer? refresh;
  Map<String, dynamic>? limit;
  bool failed = false;
  Future<void> load() async {
    try {
      final response =
          await di.sl<DioClient>().get('/api/v1/customer/purchasing-limit');
      if (mounted) {
        setState(() {
          limit = response.data['limit'] == null
              ? null
              : Map<String, dynamic>.from(response.data['limit']);
          failed = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => failed = true);
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    refresh = Timer.periodic(const Duration(seconds: 60), (_) {
      if (WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed) {
        load();
      }
    });
    load();
  }

  @override
  void dispose() {
    refresh?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) load();
  }

  @override
  Widget build(BuildContext context) {
    if (!context.watch<AuthController>().isLoggedIn()) {
      return const SizedBox.shrink();
    }
    final accountEligibility =
        context.watch<ProfileController>().userInfoModel?.purchaseEligibility;
    if (accountEligibility?['show_credit_indicator'] == false ||
        accountEligibility?['can_pay_before_subscription'] == true ||
        limit?['show_credit_indicator'] == false) {
      return const SizedBox.shrink();
    }
    if (failed) {
      return TextButton(
          onPressed: load,
          child: Text(getTranslated('credit_load_failed', context)!));
    }
    if (limit == null) return const SizedBox.shrink();
    final profileEligibility =
        context.watch<ProfileController>().userInfoModel?.purchaseEligibility;
    final profileSubscription = profileEligibility?['subscription'] as Map?;
    final profileLimit = profileSubscription?['allowance'] as Map?;
    final current = profileLimit != null &&
            (profileLimit['has_active_package'] == true ||
                (profileEligibility?['initial_order_exception_available'] !=
                        true &&
                    profileEligibility?['can_resume_initial_checkout'] != true))
        ? profileLimit
        : limit!;
    final cart = context.watch<CartController>().cartList;
    final amount = cart.where((c) => c.isChecked == true).fold<double>(
        0,
        (sum, c) =>
            sum + ((c.price ?? 0) - (c.discount ?? 0)) * (c.quantity ?? 0));
    final granted = double.tryParse('${current['granted_limit']}') ?? 0;
    final available = double.tryParse('${current['available_limit']}') ?? 0;
    final reserved =
        double.tryParse('${current['open_checkout_reserved_amount']}') ?? 0;
    final projected = available - (amount == reserved ? 0 : amount);
    final ratio = granted > 0 ? projected / granted : 0;
    final color = ratio > .5
        ? SigmaCare.success
        : ratio > .1
            ? SigmaCare.warning
            : SigmaCare.danger;
    final text = projected < 0
        ? getTranslated('credit_insufficient', context)!
        : ratio > .5
            ? getTranslated('credit_available_status', context)!
            : ratio > .1
                ? getTranslated('credit_reduced_status', context)!
                : getTranslated('credit_low_status', context)!;
    return Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            border: Border.all(color: color),
            borderRadius: BorderRadius.circular(12)),
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(widget.cart ? getTranslated('credit_indicator', context)! : getTranslated('credit_title', context)!,
              style: Theme.of(context).textTheme.titleMedium),
          Text('${getTranslated('credit_available', context)!} ${available.toStringAsFixed(2)} ${getTranslated('currency_egp', context)!} · $text',
              style: TextStyle(color: color, fontWeight: FontWeight.w700)),
          if (widget.profile)
            Text(
                '${getTranslated('credit_granted', context)!} ${granted.toStringAsFixed(2)} ${getTranslated('currency_egp', context)!} · ${getTranslated('credit_committed', context)!} ${current['committed_limit']} ${getTranslated('currency_egp', context)!}'),
          Text(
              '${getTranslated('credit_cart', context)!} ${amount.toStringAsFixed(2)} ${getTranslated('currency_egp', context)!} · ${getTranslated('credit_remaining', context)!} ${projected.toStringAsFixed(2)} ${getTranslated('currency_egp', context)!}'),
          if (widget.profile)
            TextButton(
                onPressed: () async {
                  await Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const MonthlySubscriptionScreen()));
                  await load();
                },
                child: Text(current['has_active_package'] == true
                    ? getTranslated('credit_renew_or_upgrade', context)!
                    : getTranslated('credit_choose_package', context)!)),
          if (projected < 0)
            TextButton(
                onPressed: () => showDialog<void>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                            title: Text(getTranslated('credit_insufficient', context)!),
                            content: Text(
                                _creditAdvice(context, available)),
                            actions: [
                              TextButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  child: Text(getTranslated('credit_return_to_cart', context)!)),
                              FilledButton(
                                  onPressed: () {
                                    Navigator.pop(ctx);
                                    Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (_) =>
                                                const MonthlySubscriptionScreen()));
                                  },
                                  child:
                                      Text(getTranslated('credit_renew_or_upgrade', context)!))
                            ])),
                child: Text(getTranslated('credit_show_options', context)!)),
        ]));
  }
}
