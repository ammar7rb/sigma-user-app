import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_care_tokens.dart';
import 'package:flutter_sixvalley_ecommerce/features/profile/widgets/profile_image_shortcut.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/controllers/auth_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/profile/controllers/profile_contrroller.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/not_logged_in_bottom_sheet_widget.dart';
import 'package:provider/provider.dart';
import 'package:flutter_sixvalley_ecommerce/helper/route_healper.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/localization/controllers/localization_controller.dart';

/// Account page header: title + language switch, then the customer card.
/// The card shows only the photo, the name and the customer number; tapping
/// the photo changes it and tapping the name opens the profile details.
class ProfileInfoSectionWidget extends StatelessWidget {
  const ProfileInfoSectionWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileController>(builder: (context, profile, _) {
      final guest = !Provider.of<AuthController>(context, listen: false)
          .isLoggedIn();
      final locale = Provider.of<LocalizationController>(context);
      final info = profile.userInfoModel;
      final name = '${info?.fName ?? ''} ${info?.lName ?? ''}'.trim();
      return SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(children: [
            // Narrow phones (< 360) get a slightly smaller title row.
            LayoutBuilder(builder: (context, constraints) {
              final compact = constraints.maxWidth < 360;
              return SizedBox(
                height: compact ? 48 : 52,
                child: Row(children: [
                  Expanded(
                      child: Text(getTranslated('profile', context) ?? 'Profile',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textBold.copyWith(fontSize: compact ? 20 : 22))),
                  _HeaderAction(
                    compact: compact,
                    label: locale.isLtr ? 'AR' : 'EN',
                    icon: Icons.language_rounded,
                    onTap: () => locale.setLanguage(locale.isLtr
                        ? const Locale('ar', 'SA')
                        : const Locale('en', 'US')),
                  ),
                ]),
              );
            }),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(SigmaCare.radiusShelf + 4),
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                    colors: [_cardDeep, SigmaCare.primary, _cardBright],
                    stops: [0, .55, 1],
                  ),
                ),
                child: Stack(children: [
                  // Two soft rings give the card its own look without images.
                  PositionedDirectional(
                      end: -40, top: -50, child: _ring(150, .10)),
                  PositionedDirectional(
                      end: 40, bottom: -70, child: _ring(120, .07)),
                  Padding(
                    padding: const EdgeInsets.all(18),
                    child: Row(children: [
                      _Avatar(
                        imageUrl: info?.imageFullUrl?.path,
                        guest: guest,
                        onTap: () async {
                          if (guest) {
                            showModalBottomSheet(
                                backgroundColor: Colors.transparent,
                                context: context,
                                builder: (_) => NotLoggedInBottomSheetWidget(
                                    fromPage: RouterHelper.profileScreen1));
                          } else if (info != null) {
                            await changeCustomerProfileImage(context);
                          }
                        },
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: guest
                            ? const _GuestBody()
                            : InkWell(
                                borderRadius: BorderRadius.circular(12),
                                onTap: () =>
                                    RouterHelper.getProfileScreen1Route(
                                        action: RouteAction.push),
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 4),
                                  child: Row(children: [
                                    Expanded(
                                      child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(name,
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                                style: textBold.copyWith(
                                                    color: Colors.white,
                                                    fontSize: 19,
                                                    height: 1.3)),
                                            if (info?.accountNumber !=
                                                null) ...[
                                              const SizedBox(height: 8),
                                              _CustomerNumber(
                                                  number:
                                                      info!.accountNumber!),
                                            ],
                                          ]),
                                    ),
                                    Icon(
                                        Icons.chevron_right,
                                        color: Colors.white
                                            .withValues(alpha: .8)),
                                  ]),
                                ),
                              ),
                      ),
                    ]),
                  ),
                ]),
              ),
            ),
          ]),
        ),
      );
    });
  }

  static const _cardDeep = Color(0xFF0E2A63);
  static const _cardBright = Color(0xFF2E6BD6);

  static Widget _ring(double size, double alpha) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
              color: Colors.white.withValues(alpha: alpha), width: 18),
        ),
      );
}

class _GuestBody extends StatelessWidget {
  const _GuestBody();

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(getTranslated('welcome_to_eFood', context) ?? 'Welcome to Sigma',
            style: textBold.copyWith(color: Colors.white, fontSize: 18)),
        const SizedBox(height: 10),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: SigmaCare.primary,
            visualDensity: VisualDensity.compact,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(SigmaCare.radiusControl)),
          ),
          onPressed: () => RouterHelper.getLoginRoute(
            action: RouteAction.push,
            fromPage: '${RouterHelper.dashboardScreen}?page=more',
          ),
          icon: const Icon(Icons.login_rounded, size: 18),
          label: Text(getTranslated('sign_in', context) ?? 'Sign in'),
        ),
      ]);
}

/// Round photo with a small camera badge. Without an uploaded photo it shows
/// a person icon instead of the stock picture.
class _Avatar extends StatelessWidget {
  final String? imageUrl;
  final bool guest;
  final VoidCallback onTap;
  const _Avatar(
      {required this.imageUrl, required this.guest, required this.onTap});

  bool get _hasPhoto =>
      !guest &&
      (imageUrl?.isNotEmpty ?? false) &&
      !imageUrl!.endsWith('/def.png') &&
      !imageUrl!.endsWith('/null');

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    const fallback = Icon(Icons.person_rounded, color: Colors.white, size: 36);
    return Semantics(
      button: true,
      label: guest
          ? (getTranslated('sign_in', context) ?? 'Sign in')
          : (rtl ? 'تغيير الصورة الشخصية' : 'Change profile photo'),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 68,
          height: 68,
          child: Stack(clipBehavior: Clip.none, children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: .16),
                border: Border.all(
                    color: Colors.white.withValues(alpha: .55), width: 2),
              ),
              clipBehavior: Clip.antiAlias,
              alignment: Alignment.center,
              child: _hasPhoto
                  ? CachedNetworkImage(
                      imageUrl: imageUrl!,
                      width: 68,
                      height: 68,
                      fit: BoxFit.cover,
                      placeholder: (_, __) => fallback,
                      errorWidget: (_, __, ___) => fallback)
                  : fallback,
            ),
            if (!guest)
              PositionedDirectional(
                end: -2,
                bottom: -2,
                child: Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    border: Border.all(color: SigmaCare.primary, width: 1.5),
                  ),
                  child: const Icon(Icons.photo_camera_rounded,
                      size: 14, color: SigmaCare.primary),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}

/// "رقم العميل  C000001" as a light pill on the blue card.
class _CustomerNumber extends StatelessWidget {
  final String number;
  const _CustomerNumber({required this.number});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: .14),
          borderRadius: BorderRadius.circular(SigmaCare.radiusPill),
          border: Border.all(color: Colors.white.withValues(alpha: .25)),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(getTranslated('customer_number', context)!,
              style: TextStyle(
                  fontSize: 11.5, color: Colors.white.withValues(alpha: .8))),
          const SizedBox(width: 6),
          Text('\u2066$number\u2069',
              style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: .6,
                  color: Colors.white)),
        ]),
      );
}

class _HeaderAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool compact;
  const _HeaderAction(
      {required this.icon,
      required this.onTap,
      required this.label,
      this.compact = false});

  @override
  Widget build(BuildContext context) => Material(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(13),
        child: InkWell(
          borderRadius: BorderRadius.circular(13),
          onTap: onTap,
          child: SizedBox(
            height: compact ? 38 : 42,
            width: compact ? 54 : 62,
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(icon, size: 20, color: SigmaCare.primary),
              const SizedBox(width: 3),
              Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
            ]),
          ),
        ),
      );
}
