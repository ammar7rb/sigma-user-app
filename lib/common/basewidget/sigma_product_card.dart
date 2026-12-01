import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_image_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/show_custom_snakbar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/api_response.dart';
import 'package:flutter_sixvalley_ecommerce/di_container.dart' as di;
import 'package:flutter_sixvalley_ecommerce/features/product/domain/models/product_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/domain/models/product_details_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/domain/services/product_details_service.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/widgets/cart_bottom_sheet_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/widgets/favourite_button_widget.dart';
import 'package:flutter_sixvalley_ecommerce/helper/price_converter.dart';
import 'package:flutter_sixvalley_ecommerce/helper/route_healper.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_care_tokens.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_icons.dart';

/// The one product card of the app. It copies the website card as it renders
/// on phones (`_product-large-card.blade.php` + `sigma-care.css`): white card,
/// thin border, 20px corners, square picture, discount badge, wishlist and
/// quick-view circles, two-line name, price, optional stars and an outlined
/// "add to cart" button. The store name is not shown, like on the website.
class SigmaProductCard extends StatelessWidget {
  final Product product;

  /// Picture beside the details, like the website list view.
  final bool horizontal;
  const SigmaProductCard(
      {super.key, required this.product, this.horizontal = false});

  bool get _soldOut =>
      product.productType == 'physical' && (product.currentStock ?? 0) < 1;

  bool get _clearance => (product.clearanceSale?.discountAmount ?? 0) > 0;

  double get _discount => _clearance
      ? product.clearanceSale!.discountAmount!
      : (product.discount ?? 0);

  String? get _discountType =>
      _clearance ? product.clearanceSale?.discountType : product.discountType;

  void _open() => RouterHelper.getProductDetailsRoute(
      action: RouteAction.push,
      productId: product.id,
      slug: product.slug ?? '');

  /// Same as the website: "add to cart" and the eye open the quick options sheet.
  /// The details are loaded here, so an open product page keeps its own data.
  Future<void> _quickView(BuildContext context) async {
    final ApiResponseModel response =
        await di.sl<ProductDetailsService>().get(product.slug ?? '');
    if (!context.mounted) return;
    if (response.response?.statusCode != 200) {
      showCustomSnackBarWidget(response.error?.toString(), context,
          snackBarType: SnackBarType.error);
      return;
    }
    final details = ProductDetailsModel.fromJson(response.response!.data);
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CartBottomSheetWidget(product: details),
    );
  }

  String _discountLabel(BuildContext context) {
    final percent = _discountType == 'percent' || _discountType == 'percentage';
    final value = _discount % 1 == 0
        ? _discount.toStringAsFixed(0)
        : _discount.toStringAsFixed(1);
    return percent
        ? '-\u2066$value%\u2069'
        : '-${PriceConverter.convertPrice(context, _discount)}';
  }

  @override
  Widget build(BuildContext context) {
    final arabic = Directionality.of(context) == TextDirection.rtl;
    final picture = _Picture(
      product: product,
      soldOut: _soldOut,
      discountLabel: _discount > 0 ? _discountLabel(context) : null,
      soldOutLabel: arabic
          ? 'هذا المنتج غير متاح حاليًا'
          : 'This item is currently unavailable',
      quickViewLabel: arabic ? 'عرض سريع' : 'Quick view',
      onQuickView: () => _quickView(context),
    );
    _Summary summary(bool fill) => _Summary(
          fill: fill,
          product: product,
          discount: _discount,
          discountType: _discountType,
          soldOut: _soldOut,
          cartLabel: _soldOut
              ? (arabic ? 'غير متوفر حاليًا' : 'Out of stock')
              : (arabic ? 'أضف إلى السلة' : 'Add to cart'),
          onAddToCart: () => _quickView(context),
        );
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(SigmaCare.radiusHero),
        boxShadow: [
          BoxShadow(
              color: SigmaCare.ink.withValues(alpha: .06),
              blurRadius: 14,
              offset: const Offset(0, 4)),
        ],
      ),
      child: Material(
        color: SigmaCare.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SigmaCare.radiusHero),
          side: const BorderSide(color: SigmaCare.subtleBorder, width: .6),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: _open,
          highlightColor: SigmaCare.primaryLight,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: horizontal
                ? Row(children: [
                    SizedBox(width: 104, child: picture),
                    const SizedBox(width: SigmaCare.space12),
                    Expanded(child: summary(false)),
                  ])
                // Grids with a fixed cell height stretch the card; masonry grids and
                // lists give it unbounded height, so it then takes its natural height.
                : LayoutBuilder(
                    builder: (context, box) => Column(
                      mainAxisSize: box.hasBoundedHeight
                          ? MainAxisSize.max
                          : MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        picture,
                        const SizedBox(height: SigmaCare.space8),
                        if (box.hasBoundedHeight)
                          Expanded(child: summary(true))
                        else
                          summary(false),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _Picture extends StatelessWidget {
  final Product product;
  final bool soldOut;
  final String? discountLabel;
  final String soldOutLabel;
  final String quickViewLabel;
  final VoidCallback onQuickView;
  const _Picture({
    required this.product,
    required this.soldOut,
    required this.discountLabel,
    required this.soldOutLabel,
    required this.quickViewLabel,
    required this.onQuickView,
  });

  @override
  Widget build(BuildContext context) => AspectRatio(
        aspectRatio: 1,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(SigmaCare.radiusControl),
          child: Stack(fit: StackFit.expand, children: [
            // Soft tinted backdrop so white product photos keep an edge.
            const ColoredBox(color: SigmaCare.productSurface),
            Padding(
              padding: const EdgeInsets.all(10),
              child: CustomImageWidget(
                  image: product.thumbnailFullUrl?.path ?? '',
                  fit: BoxFit.contain),
            ),
            if (discountLabel != null)
              PositionedDirectional(
                top: 6,
                start: 6,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                      color: SigmaCare.danger,
                      borderRadius:
                          BorderRadius.circular(SigmaCare.radiusPill)),
                  child: Text(discountLabel!,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w700)),
                ),
              ),
            PositionedDirectional(
              top: 6,
              end: 6,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                FavouriteButtonWidget(productId: product.id, sigmaCircle: true),
                const SizedBox(height: SigmaCare.space4),
                _CircleButton(
                    icon: SigmaIcons.eye,
                    label: quickViewLabel,
                    onTap: onQuickView),
              ]),
            ),
            if (soldOut)
              PositionedDirectional(
                start: 0,
                end: 0,
                bottom: 0,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(vertical: 5, horizontal: 8),
                  color: const Color(0xCC172942),
                  child: Text(soldOutLabel,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style:
                          const TextStyle(color: Colors.white, fontSize: 10.5)),
                ),
              ),
          ]),
        ),
      );
}

class _Summary extends StatelessWidget {
  /// True when the card has a fixed height: the price row is pushed to the bottom.
  final bool fill;
  final Product product;
  final double discount;
  final String? discountType;
  final bool soldOut;
  final String cartLabel;
  final VoidCallback onAddToCart;
  const _Summary({
    required this.fill,
    required this.product,
    required this.discount,
    required this.discountType,
    required this.soldOut,
    required this.cartLabel,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    final rating = product.rating;
    final average = double.tryParse((rating?.isNotEmpty ?? false)
            ? rating!.first.average ?? '0'
            : '0') ??
        0;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Column(
        mainAxisSize: fill ? MainAxisSize.max : MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 36,
            child: Text(product.name ?? '',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 12.5,
                    height: 1.45,
                    fontWeight: FontWeight.w700,
                    color: SigmaCare.ink)),
          ),
          if (average > 0) ...[
            const SizedBox(height: 2),
            Row(children: [
              const Icon(SigmaIcons.starFill, size: 11, color: SigmaCare.gold),
              const SizedBox(width: 3),
              Text(
                  '${average.toStringAsFixed(1)} (${product.reviewCount ?? 0})',
                  style:
                      const TextStyle(fontSize: 10.5, color: SigmaCare.muted)),
            ]),
          ],
          if (fill) const Spacer() else const SizedBox(height: 8),
          // Price (never wraps: it scales down) and a round cart button.
          Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (discount > 0)
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Text(
                            PriceConverter.convertPrice(
                                context, product.unitPrice),
                            maxLines: 1,
                            style: const TextStyle(
                                fontSize: 10.5,
                                color: SigmaCare.muted,
                                decoration: TextDecoration.lineThrough,
                                decorationColor: SigmaCare.muted)),
                      ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text(
                          PriceConverter.convertPrice(
                              context, product.unitPrice,
                              discount: discount > 0 ? discount : null,
                              discountType: discount > 0 ? discountType : null),
                          maxLines: 1,
                          style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: SigmaCare.primary,
                              fontFeatures: [FontFeature.tabularFigures()])),
                    ),
                  ]),
            ),
            const SizedBox(width: 6),
            Semantics(
              button: true,
              label: cartLabel,
              child: Material(
                color: soldOut ? SigmaCare.page : SigmaCare.primaryLight,
                shape: const CircleBorder(),
                child: InkWell(
                  onTap: soldOut ? null : onAddToCart,
                  customBorder: const CircleBorder(),
                  child: SizedBox(
                    width: 34,
                    height: 34,
                    child: Icon(
                        soldOut
                            ? Icons.remove_shopping_cart_outlined
                            : SigmaIcons.cartPlus,
                        size: 16,
                        color: soldOut ? SigmaCare.muted : SigmaCare.primary),
                  ),
                ),
              ),
            ),
          ]),
        ],
      ),
    );
  }
}

/// Small white circle with a primary icon, like `.product__actions a` on the website.
class _CircleButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _CircleButton(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        child: Material(
          color: SigmaCare.surface,
          shape: const CircleBorder(
              side: BorderSide(color: SigmaCare.subtleBorder, width: .8)),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
                width: 32,
                height: 32,
                child: Icon(icon, size: 14, color: SigmaCare.primary)),
          ),
        ),
      );
}

/// Card width in horizontal rows. On phones two cards fit beside each other
/// with room to spare; wider screens use 164 / 180px.
double sigmaRailCardWidth(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width;
  if (width < 576) return ((width - 56) / 2).clamp(140.0, 180.0);
  return width < 900 ? 164 : 180;
}

/// Row height for a card of [cardWidth]: square picture, two-line name and the price row.
double sigmaRailHeight(double cardWidth) => cardWidth + 100;
