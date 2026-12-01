import 'dart:async';

import 'package:flutter_sixvalley_ecommerce/features/subscription/screens/monthly_subscription_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_care_tokens.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_icons.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/sigma_section.dart';
import 'package:flutter_sixvalley_ecommerce/features/credit_products/screens/credit_products_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/subscription/widgets/credit_limit_strip.dart';
import 'package:flutter_sixvalley_ecommerce/features/profile/controllers/profile_contrroller.dart';
import 'package:flutter_sixvalley_ecommerce/features/profile/widgets/customer_communication_header.dart';
import 'package:flutter_sixvalley_ecommerce/features/splash/controllers/splash_controller.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/sigma_responsive_content.dart';
import 'package:dio/dio.dart';
import 'package:flutter_sixvalley_ecommerce/data/datasource/remote/dio/dio_client.dart';
import 'package:flutter_sixvalley_ecommerce/di_container.dart' as di;
import 'package:flutter_sixvalley_ecommerce/features/more/domain/models/account_overview_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/wallet/screens/customer_wallet_screen.dart';
import 'package:flutter_sixvalley_ecommerce/helper/route_healper.dart';
import 'package:flutter_sixvalley_ecommerce/features/more/widgets/logout_confirm_bottom_sheet_widget.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/controllers/auth_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/more/widgets/profile_info_section_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/more/widgets/more_horizontal_section_widget.dart';
import 'package:provider/provider.dart';

class MoreScreen extends StatefulWidget {
  const MoreScreen({super.key});
  @override
  State<MoreScreen> createState() => _MoreScreenState();
}

/// Wallet and package side by side (same size), then the credit strip.
class _AccountOverviewSection extends StatelessWidget {
  final AccountOverviewModel? data;
  final bool loading;
  final String? error;
  final Future<void> Function() onRetry;
  final Future<void> Function() onChanged;

  const _AccountOverviewSection({
    required this.data,
    required this.loading,
    required this.error,
    required this.onRetry,
    required this.onChanged,
  });

  String _compact(dynamic raw) {
    final value = double.tryParse('$raw') ?? 0;
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(value % 1000000 == 0 ? 0 : 1)}M';
    }
    if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(value % 1000 == 0 ? 0 : 1)}K';
    }
    return value.toStringAsFixed(value % 1 == 0 ? 0 : 2);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: SigmaCare.space16),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: data == null
            ? Container(
                key: ValueKey(error ?? loading),
                height: 120,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(SigmaCare.radiusHero),
                ),
                child: error == null
                    ? const CircularProgressIndicator()
                    : TextButton.icon(
                        onPressed: onRetry,
                        icon: const Icon(Icons.refresh_rounded),
                        label: Text(error!),
                      ),
              )
            : Column(children: [
                // IntrinsicHeight + stretch keeps both blocks the same height
                // even when the package text runs to two lines.
                IntrinsicHeight(
                  child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _BalanceCard(
                            title: getTranslated('wallet_balance', context) ??
                                'Wallet Balance',
                            value:
                                '${_compact(data!.purchaseBalance)} ${getTranslated('egp_short', context) ?? 'EGP'}',
                            action: getTranslated('wallet_make_deposit', context) ??
                                'Deposit',
                            icon: SigmaIcons.wallet2,
                            color: SigmaCare.primary,
                            surface: SigmaCare.primaryLight,
                            onTap: () async {
                              await Navigator.of(context).push(MaterialPageRoute(
                                builder: (_) => const CustomerWalletScreen(
                                    initialWallet: 'purchase'),
                              ));
                              await onChanged();
                            },
                          ),
                        ),
                        const SizedBox(width: SigmaCare.space12),
                        Expanded(
                          child: _BalanceCard(
                            title: getTranslated('monthly_package', context)!,
                            value: data!.subscriptionActive
                                ? (data!.subscriptionPackageName ?? '')
                                : getTranslated('subscribe_or_renew', context)!,
                            detail: data!.subscriptionActive
                                ? getTranslated('package_days_left', context)!
                                    .replaceAll('{days}',
                                        '${data!.subscriptionRemainingDays}')
                                : null,
                            action: getTranslated('package_details', context)!,
                            icon: SigmaIcons.calendarCheck,
                            color: SigmaCare.success,
                            surface: _successSurface,
                            onTap: () async {
                              await Navigator.of(context).push(MaterialPageRoute(
                                builder: (_) => const MonthlySubscriptionScreen(),
                              ));
                              await onChanged();
                            },
                          ),
                        ),
                      ]),
                ),
                const SizedBox(height: SigmaCare.space4),
                const CreditLimitStrip(profile: true),
              ]),
      ),
    );
  }

  static const _successSurface = Color(0xFFEAF6F0);
}

class _BalanceCard extends StatelessWidget {
  final String title;
  final String value;
  final String? detail;
  final String action;
  final IconData icon;
  final Color color;
  final Color surface;
  final Future<void> Function() onTap;
  const _BalanceCard({
    required this.title,
    required this.value,
    this.detail,
    required this.action,
    required this.icon,
    required this.color,
    required this.surface,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Material(
        color: surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SigmaCare.radiusHero),
          side: BorderSide(color: color.withValues(alpha: .18)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => onTap(),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: .12),
                      borderRadius: BorderRadius.circular(SigmaCare.radiusField),
                    ),
                    child: Icon(icon, color: color, size: 18),
                  ),
                  const SizedBox(width: SigmaCare.space8),
                  Expanded(
                    child: Text(title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            color: color.withValues(alpha: .85),
                            fontSize: 12,
                            fontWeight: FontWeight.w600)),
                  ),
                ]),
                const SizedBox(height: 12),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(value,
                      style: TextStyle(
                          color: color,
                          fontSize: 20,
                          fontWeight: FontWeight.w800)),
                ),
                if (detail != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(detail!,
                        style: TextStyle(
                            color: color.withValues(alpha: .8), fontSize: 12)),
                  ),
                const Spacer(),
                const SizedBox(height: 10),
                Text(action,
                    style: TextStyle(
                        color: color,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ),
      );
}

/// Notifications, messages and orders as three equal blocks with unread badges.
class _QuickBlocks extends StatefulWidget {
  const _QuickBlocks();
  @override
  State<_QuickBlocks> createState() => _QuickBlocksState();
}

class _QuickBlocksState extends State<_QuickBlocks> with WidgetsBindingObserver {
  Map<String, int> _totals = {};
  Timer? _timer;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted && ModalRoute.of(context)?.isCurrent != false) _refresh();
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _refresh() async {
    if (_busy) return;
    _busy = true;
    try {
      final response =
          await di.sl<DioClient>().get('/api/v1/customer/communication');
      if (mounted) {
        setState(() => _totals = {
              for (final type in ['messages', 'notifications'])
                type: (response.data[type]['total'] as num).toInt()
            });
      }
    } catch (_) {
      // Badges are a hint only; the pages themselves show errors and retry.
    } finally {
      _busy = false;
    }
  }

  Future<void> _openNotifications() async {
    final direction = Directionality.of(context);
    await Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => Directionality(
            textDirection: direction,
            child: const CustomerCommunicationPage(type: 'notifications'))));
    await _refresh();
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(
            SigmaCare.space16, SigmaCare.space4, SigmaCare.space16, SigmaCare.space16),
        child: Row(children: [
          Expanded(
              child: _QuickBlock(
                  icon: SigmaIcons.bell,
                  label: communicationLabel(context, 'notifications'),
                  badge: _totals['notifications'] ?? 0,
                  onTap: _openNotifications)),
          const SizedBox(width: SigmaCare.space12),
          Expanded(
              child: _QuickBlock(
                  icon: SigmaIcons.chatDots,
                  label: communicationLabel(context, 'messages'),
                  badge: _totals['messages'] ?? 0,
                  onTap: () async => RouterHelper.getSupportTicketRoute(
                      action: RouteAction.push))),
          const SizedBox(width: SigmaCare.space12),
          Expanded(
              child: _QuickBlock(
                  icon: SigmaIcons.boxSeam,
                  label: getTranslated('account_orders', context)!,
                  onTap: () async => RouterHelper.getOrderScreenRoute(
                      action: RouteAction.push))),
        ]),
      );
}

class _QuickBlock extends StatelessWidget {
  final IconData icon;
  final String label;
  final int badge;
  final Future<void> Function() onTap;
  const _QuickBlock(
      {required this.icon,
      required this.label,
      this.badge = 0,
      required this.onTap});

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: badge > 0 ? '$label ($badge)' : label,
        excludeSemantics: true,
        child: Material(
          color: Theme.of(context).cardColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(SigmaCare.radiusCard),
            side: const BorderSide(color: SigmaCare.subtleBorder),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => onTap(),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
              child: Column(children: [
                Badge(
                  isLabelVisible: badge > 0,
                  backgroundColor: SigmaCare.danger,
                  label: Text(badge > 99 ? '99+' : '$badge'),
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: SigmaCare.primaryLight,
                      borderRadius: BorderRadius.circular(SigmaCare.radiusControl),
                    ),
                    child: Icon(icon, color: SigmaCare.primary, size: 20),
                  ),
                ),
                const SizedBox(height: 8),
                Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: SigmaCare.ink)),
              ]),
            ),
          ),
        ),
      );
}

class _MoreScreenState extends State<MoreScreen> {
  String? version;
  AccountOverviewModel? _walletOverview;
  String? _walletOverviewError;
  bool _walletOverviewLoading = false;

  @override
  void initState() {
    if (Provider.of<AuthController>(context, listen: false).isLoggedIn()) {
      version = Provider.of<SplashController>(context, listen: false)
              .configModel!
              .softwareVersion ??
          'version';
      Provider.of<ProfileController>(context, listen: false)
          .getUserInfo(context);
      WidgetsBinding.instance
          .addPostFrameCallback((_) => _loadWalletOverview());
    }
    super.initState();
  }

  Future<void> _loadWalletOverview() async {
    if (_walletOverviewLoading ||
        !Provider.of<AuthController>(context, listen: false).isLoggedIn()) {
      return;
    }
    setState(() {
      _walletOverviewLoading = true;
      _walletOverviewError = null;
    });
    try {
      final response =
          await di.sl<DioClient>().get('/api/v1/customer/wallet/overview');
      if (mounted) {
        setState(() => _walletOverview = AccountOverviewModel.fromJson(
            Map<String, dynamic>.from(response.data)));
      }
    } on DioException {
      if (mounted) {
        setState(() => _walletOverviewError =
            getTranslated('wallet_load_failed', context));
      }
    } catch (_) {
      if (mounted) {
        setState(() => _walletOverviewError =
            getTranslated('wallet_load_failed', context));
      }
    } finally {
      if (mounted) setState(() => _walletOverviewLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final arabic = Directionality.of(context) == TextDirection.rtl;
    String t(String key) => getTranslated(key, context)!;
    void openCredit() => Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => const CreditProductsScreen()));
    void openDevices() => RouterHelper.getDashboardRoute(
        page: 'medical_devices', action: RouteAction.push);
    return Scaffold(
        body: SigmaResponsiveContent(
            child: RefreshIndicator(
                onRefresh: _loadWalletOverview,
                child: ListView(children: [
                  const ProfileInfoSectionWidget(),
                  if (auth.isLoggedIn()) ...[
                    _AccountOverviewSection(
                        data: _walletOverview,
                        loading: _walletOverviewLoading,
                        error: _walletOverviewError,
                        onRetry: _loadWalletOverview,
                        onChanged: _loadWalletOverview),
                    const _QuickBlocks(),
                    SigmaSection(children: [
                      SigmaMenuTile(
                          icon: SigmaIcons.person,
                          title: t('account_profile'),
                          onTap: () => RouterHelper.getProfileScreen1Route(
                              action: RouteAction.push)),
                      SigmaMenuTile(
                          icon: SigmaIcons.wallet2,
                          title: t('account_wallet'),
                          onTap: () => RouterHelper.getWalletRoute(
                              action: RouteAction.push)),
                      SigmaMenuTile(
                          icon: SigmaIcons.calendarCheck,
                          title: t('account_subscriptions'),
                          onTap: () => RouterHelper.getMonthlySubscriptionRoute(
                              action: RouteAction.push)),
                      SigmaMenuTile(
                          icon: SigmaIcons.creditCard2Front,
                          title: arabic
                              ? 'اشترِ الآن وادفع لاحقًا'
                              : 'Buy now, pay later',
                          onTap: openCredit),
                      SigmaMenuTile(
                          icon: SigmaIcons.heartPulse,
                          title: arabic ? 'الأجهزة الطبية' : 'Medical devices',
                          onTap: openDevices),
                      SigmaMenuTile(
                          icon: SigmaIcons.truck,
                          title: t('orders_track'),
                          onTap: () => RouterHelper.getGuestTrackOrderRoute(
                              action: RouteAction.push)),
                      SigmaMenuTile(
                          icon: SigmaIcons.gear,
                          title: t('account_settings'),
                          onTap: () => RouterHelper.getSettingsRoute(
                              action: RouteAction.push)),
                    ]),
                    SigmaSection(children: [
                      SigmaMenuTile(
                          icon: SigmaIcons.boxArrowLeft,
                          title: t('account_sign_out'),
                          danger: true,
                          onTap: () => showModalBottomSheet<void>(
                              context: context,
                              backgroundColor: Colors.transparent,
                              builder: (_) =>
                                  const LogoutCustomBottomSheetWidget())),
                    ]),
                  ] else ...[
                    const MoreHorizontalSection(),
                    const SizedBox(height: SigmaCare.space16),
                    SigmaSection(children: [
                      SigmaMenuTile(
                          icon: SigmaIcons.boxArrowInRight,
                          title: arabic ? 'تسجيل الدخول' : 'Sign in',
                          onTap: () => RouterHelper.getLoginRoute(
                              action: RouteAction.push)),
                      SigmaMenuTile(
                          icon: SigmaIcons.lock,
                          title:
                              arabic ? 'نسيت كلمة المرور؟' : 'Forgot password?',
                          onTap: () => RouterHelper.getForgetPasswordScreenRoute(
                              action: RouteAction.push)),
                    ]),
                    SigmaSection(children: [
                      SigmaMenuTile(
                          icon: SigmaIcons.truck,
                          title: t('orders_track'),
                          onTap: () => RouterHelper.getGuestTrackOrderRoute(
                              action: RouteAction.push)),
                      SigmaMenuTile(
                          icon: SigmaIcons.creditCard2Front,
                          title: arabic
                              ? 'اشترِ الآن وادفع لاحقًا'
                              : 'Buy now, pay later',
                          onTap: openCredit),
                      SigmaMenuTile(
                          icon: SigmaIcons.heartPulse,
                          title: arabic ? 'الأجهزة الطبية' : 'Medical devices',
                          onTap: openDevices),
                      SigmaMenuTile(
                          icon: SigmaIcons.gear,
                          title: t('account_settings'),
                          onTap: () => RouterHelper.getSettingsRoute(
                              action: RouteAction.push)),
                    ]),
                  ],
                  const SizedBox(height: SigmaCare.space8),
                ]))));
  }
}
