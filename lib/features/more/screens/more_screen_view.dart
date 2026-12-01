import 'package:flutter_sixvalley_ecommerce/features/subscription/screens/monthly_subscription_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_care_tokens.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_icons.dart';
import 'package:flutter_sixvalley_ecommerce/features/credit_products/screens/credit_products_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/subscription/widgets/credit_limit_strip.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/features/profile/controllers/profile_contrroller.dart';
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
      padding: const EdgeInsets.fromLTRB(Dimensions.paddingSizeDefault, 0,
          Dimensions.paddingSizeDefault, Dimensions.paddingSizeSmall),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: data == null
            ? Container(
                key: ValueKey(error ?? loading),
                height: 92,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(18),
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
                Row(children: [
                  Expanded(
                    child: _BalanceCard(
                      title: getTranslated('wallet_balance', context) ??
                          'Wallet Balance',
                      value:
                          '${_compact(data!.purchaseBalance)} ${getTranslated('egp_short', context) ?? 'EGP'}',
                      icon: SigmaIcons.wallet2,
                      color: Theme.of(context).primaryColor,
                      onTap: () async {
                        await Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => const CustomerWalletScreen(
                              initialWallet: 'purchase'),
                        ));
                        await onChanged();
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _BalanceCard(
                      title: getTranslated('monthly_package', context)!,
                      value: data!.subscriptionActive
                          ? '${getTranslated('package_paid', context)!} · ${data!.subscriptionPackageName ?? ''}\n${getTranslated('package_days_left', context)!.replaceAll('{days}', '${data!.subscriptionRemainingDays}')}'
                          : getTranslated('subscribe_or_renew', context)!,
                      icon: SigmaIcons.calendarCheck,
                      color: SigmaCare.success,
                      onTap: () async {
                        await Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => const MonthlySubscriptionScreen(),
                        ));
                        await onChanged();
                      },
                    ),
                  ),
                ]),
                const CreditLimitStrip(profile: true),
              ]),
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final Future<void> Function() onTap;
  const _BalanceCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Material(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: () => onTap(),
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: color.withValues(alpha: .18)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(height: 10),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(value,
                      style: TextStyle(
                          color: color,
                          fontSize: 18,
                          fontWeight: FontWeight.w800)),
                ),
                const SizedBox(height: 3),
                Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: Theme.of(context).hintColor, fontSize: 11)),
                const SizedBox(height: 8),
                Text(getTranslated('wallet_make_deposit', context) ?? 'Deposit',
                    style: TextStyle(
                        color: color,
                        fontSize: 11,
                        fontWeight: FontWeight.w700)),
              ],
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
    Widget menu(IconData icon, String ar, String en, VoidCallback action) =>
        ListTile(
            leading: Icon(icon, color: Theme.of(context).primaryColor),
            title: Text(arabic ? ar : en),
            trailing: const Icon(Icons.chevron_right_rounded, color: SigmaCare.muted),
            onTap: action);
    Widget localizedMenu(IconData icon, String key, VoidCallback action) {
      final label = getTranslated(key, context)!;
      return menu(icon, label, label, action);
    }
    return Scaffold(
        body: SigmaResponsiveContent(
            child: RefreshIndicator(
                onRefresh: _loadWalletOverview,
                child: ListView(children: [
                  const ProfileInfoSectionWidget(),
                  const MoreHorizontalSection(),
                  if (auth.isLoggedIn()) ...[
                    _AccountOverviewSection(
                        data: _walletOverview,
                        loading: _walletOverviewLoading,
                        error: _walletOverviewError,
                        onRetry: _loadWalletOverview,
                        onChanged: _loadWalletOverview),
                    localizedMenu(SigmaIcons.person, 'account_profile',
                        () => RouterHelper.getProfileScreen1Route(action: RouteAction.push)),
                    localizedMenu(SigmaIcons.boxSeam, 'account_orders',
                        () => RouterHelper.getOrderScreenRoute(action: RouteAction.push)),
                    localizedMenu(SigmaIcons.wallet2, 'account_wallet',
                        () => RouterHelper.getWalletRoute(action: RouteAction.push)),
                    localizedMenu(SigmaIcons.calendarCheck, 'account_subscriptions',
                        () => RouterHelper.getMonthlySubscriptionRoute(action: RouteAction.push)),
                    localizedMenu(Icons.settings_outlined, 'account_settings',
                        () => RouterHelper.getSettingsRoute(action: RouteAction.push)),
                    localizedMenu(SigmaIcons.chatDots, 'account_support',
                        () => RouterHelper.getSupportTicketRoute(action: RouteAction.push)),
                    localizedMenu(SigmaIcons.boxArrowLeft, 'account_sign_out',
                        () => showModalBottomSheet<void>(
                            context: context,
                            backgroundColor: Colors.transparent,
                            builder: (_) => const LogoutCustomBottomSheetWidget())),
                  ] else ...[
                    menu(SigmaIcons.lock, 'نسيت كلمة المرور؟', 'Forgot password?',
                        () => RouterHelper.getForgetPasswordScreenRoute(action: RouteAction.push)),
                    menu(SigmaIcons.boxArrowLeft, 'تسجيل الدخول', 'Sign in',
                        () => RouterHelper.getLoginRoute(action: RouteAction.push)),
                  ],
                  localizedMenu(SigmaIcons.boxSeam, 'orders_track',
                      () => RouterHelper.getGuestTrackOrderRoute(action: RouteAction.push)),
                  menu(SigmaIcons.creditCard2Front, 'اشترِ الآن وادفع لاحقًا', 'Buy now, pay later',
                      () => Navigator.of(context).push(MaterialPageRoute<void>(
                          builder: (_) => const CreditProductsScreen()))),
                  menu(Icons.medical_services_outlined, 'الأجهزة الطبية', 'Medical devices',
                      () => RouterHelper.getDashboardRoute(
                          page: 'medical_devices', action: RouteAction.push)),
                  const SizedBox(height: 24),
                ]))));
  }
}
