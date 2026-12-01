import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/features/splash/controllers/splash_controller.dart';
import 'package:flutter_sixvalley_ecommerce/helper/route_healper.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_care_tokens.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_icons.dart';
import 'package:provider/provider.dart';

/// Warranty note as a soft info card with a shield icon.
class SigmaProductPolicyWidget extends StatelessWidget {
  const SigmaProductPolicyWidget({super.key});
  @override
  Widget build(BuildContext context) {
    final arabic = Directionality.of(context) == TextDirection.rtl;
    final pages = context.watch<SplashController>().defaultBusinessPages ?? [];
    final terms = pages.where((page) => page.slug == 'terms-and-conditions');
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: SigmaCare.primaryLight.withValues(alpha: .6),
        borderRadius: BorderRadius.circular(SigmaCare.radiusCard),
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Padding(
          padding: EdgeInsets.only(top: 2),
          child: Icon(SigmaIcons.shieldCheck, size: 18, color: SigmaCare.primary),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
                arabic
                    ? 'ضمان السلعة وعيوب الصناعة يخضع لسياسة المصنع أو التاجر الأصلي. تساعدكم سيجما في الاستبدال أو الاسترجاع وفقًا لشروط المورد.'
                    : 'Product warranty and manufacturing defects are subject to the manufacturer or original supplier policy. SIGMA assists with replacements and returns under the supplier terms.',
                style: const TextStyle(
                    fontSize: 12.5, height: 1.75, color: SigmaCare.muted)),
            if (terms.isNotEmpty)
              InkWell(
                onTap: () => RouterHelper.getHtmlViewRoute(page: terms.first),
                child: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                      arabic
                          ? 'الشروط والأحكام وسياسة الخصوصية'
                          : 'Terms, Conditions & Privacy Policy',
                      style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: SigmaCare.primary,
                          decoration: TextDecoration.underline,
                          decorationColor: SigmaCare.primary)),
                ),
              ),
          ]),
        ),
      ]),
    );
  }
}
