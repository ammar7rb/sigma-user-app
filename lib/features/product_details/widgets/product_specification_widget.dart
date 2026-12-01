import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/helper/route_healper.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_care_tokens.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_icons.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:url_launcher/url_launcher.dart';

/// "مواصفات المنتج" card: header with an icon, production/expiry dates as two
/// small tiles, then the description. Long descriptions fade out with a
/// "see more" button that opens the full text.
class ProductSpecificationWidget extends StatelessWidget {
  final String productSpecification;
  final String? productionDate;
  final String? expiryDate;

  const ProductSpecificationWidget({
    super.key,
    required this.productSpecification,
    this.productionDate,
    this.expiryDate,
  });

  bool get _long => productSpecification.length > 400;

  @override
  Widget build(BuildContext context) {
    final hasDates = productionDate != null || expiryDate != null;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(SigmaCare.radiusShelf),
        border: Border.all(color: SigmaCare.subtleBorder),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          child: Row(children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: SigmaCare.primaryLight,
                borderRadius: BorderRadius.circular(SigmaCare.radiusField),
              ),
              child: const Icon(SigmaIcons.clipboard2Pulse,
                  size: 17, color: SigmaCare.primary),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(getTranslated('product_specification', context) ?? '',
                  style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: SigmaCare.ink)),
            ),
          ]),
        ),
        const Divider(height: 1, color: SigmaCare.subtleBorder),
        if (hasDates)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(children: [
              Expanded(
                  child: _DateTile(
                      label: getTranslated('production_date', context) ?? '',
                      value: productionDate)),
              const SizedBox(width: 10),
              Expanded(
                  child: _DateTile(
                      label: getTranslated('expiry_date', context) ?? '',
                      value: expiryDate)),
            ]),
          ),
        if (productSpecification.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: _long
                ? SizedBox(
                    height: 150,
                    child: ShaderMask(
                      // Fade the cut-off text instead of a hard edge.
                      shaderCallback: (rect) => const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.black, Colors.black, Colors.transparent],
                        stops: [0, .7, 1],
                      ).createShader(rect),
                      blendMode: BlendMode.dstIn,
                      child: SingleChildScrollView(
                        physics: const NeverScrollableScrollPhysics(),
                        child: _html(context),
                      ),
                    ),
                  )
                : _html(context),
          ),
        if (_long)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(8, 0, 8, 6),
              child: TextButton.icon(
                onPressed: () =>
                    RouterHelper.getSpecificationRoute(productSpecification),
                icon: const Icon(Icons.chevron_right, size: 18),
                label: Text(getTranslated('see_more...', context) ?? ''),
              ),
            ),
          )
        else
          const SizedBox(height: 12),
      ]),
    );
  }

  Widget _html(BuildContext context) => HtmlWidget(
        productSpecification,
        onTapUrl: (String url) =>
            launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
        textStyle: const TextStyle(
            color: SigmaCare.ink, fontSize: 13.5, height: 1.75),
      );
}

class _DateTile extends StatelessWidget {
  final String label;
  final String? value;
  const _DateTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: SigmaCare.productSurface,
          borderRadius: BorderRadius.circular(SigmaCare.radiusControl),
          border: Border.all(color: SigmaCare.subtleBorder),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label,
              style: const TextStyle(fontSize: 11.5, color: SigmaCare.muted)),
          const SizedBox(height: 2),
          Text('\u2066${value ?? '-'}\u2069',
              style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: SigmaCare.ink)),
        ]),
      );
}
