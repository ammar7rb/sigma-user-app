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
/// soft shadow, square picture with the discount badge, wishlist heart,
/// rating and a round "add to cart" button on it, then a one-line name and the
/// price. The store name is not shown, like on the website.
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

  /// Same as the website: "add to cart" opens the quick options sheet.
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
    final rating = product.rating;
    final average = double.tryParse((rating?.isNotEmpty ?? false)
            ? rating!.first.average ?? '0'
            : '0') ??
        0;
    final picture = _Picture(
      product: product,
      soldOut: _soldOut,
      rating: average,
      discountLabel: _discount > 0 ? _discountLabel(context) : null,
      soldOutLabel: arabic
          ? 'هذا المنتج غير متاح حاليًا'
          : 'This item is currently unavailable',
      cartLabel: arabic ? 'أضف إلى السلة' : 'Add to cart',
      onAddToCart: () => _quickView(context),
    );
    final summary = _Summary(
        product: product, discount: _discount, discountType: _discountType);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(SigmaCare.radiusCard),
        boxShadow: [
          BoxShadow(
              color: SigmaCare.ink.withValues(alpha: .07),
              blurRadius: 12,
              offset: const Offset(0, 3)),
        ],
      ),
      child: Material(
        color: SigmaCare.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SigmaCare.radiusCard),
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
                    Expanded(child: summary),
                  ])
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      picture,
                      const SizedBox(height: 6),
                      summary,
                    ],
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
  final double rating;
  final String? discountLabel;
  final String soldOutLabel;
  final String cartLabel;
  final VoidCallback onAddToCart;
  const _Picture({
    required this.product,
    required this.soldOut,
    required this.rating,
    required this.discountLabel,
    required this.soldOutLabel,
    required this.cartLabel,
    required this.onAddToCart,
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
              padding: const EdgeInsets.all(6),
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
              child: FavouriteButtonWidget(
                  productId: product.id, sigmaCircle: true),
            ),
            if (rating > 0 && !soldOut)
              PositionedDirectional(
                start: 6,
                bottom: 6,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                      color: SigmaCare.surface,
                      borderRadius:
                          BorderRadius.circular(SigmaCare.radiusPill)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(SigmaIcons.starFill,
                        size: 10, color: SigmaCare.gold),
                    const SizedBox(width: 3),
                    Text(
                        '\u2066${rating.toStringAsFixed(1)} (${product.reviewCount ?? 0})\u2069',
                        style: const TextStyle(
                            fontSize: 10, color: SigmaCare.muted)),
                  ]),
                ),
              ),
            if (!soldOut)
              PositionedDirectional(
                end: 6,
                bottom: 6,
                child: Semantics(
                  button: true,
                  label: cartLabel,
                  child: Material(
                    color: SigmaCare.primary,
                    elevation: 2,
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: onAddToCart,
                      customBorder: const CircleBorder(),
                      child: const SizedBox(
                          width: 34,
                          height: 34,
                          child: Icon(SigmaIcons.cartPlus,
                              size: 16, color: Colors.white)),
                    ),
                  ),
                ),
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
  final Product product;
  final double discount;
  final String? discountType;
  const _Summary({
    required this.product,
    required this.discount,
    required this.discountType,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(product.name ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 12.5,
                    height: 1.45,
                    fontWeight: FontWeight.w600,
                    color: SigmaCare.ink)),
            const SizedBox(height: 2),
            // One line that scales down: the price never wraps.
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text(
                    PriceConverter.convertPrice(context, product.unitPrice,
                        discount: discount > 0 ? discount : null,
                        discountType: discount > 0 ? discountType : null),
                    maxLines: 1,
                    style: const TextStyle(
                        fontSize: 15,
                        height: 1.35,
                        fontWeight: FontWeight.w800,
                        color: SigmaCare.primary,
                        fontFeatures: [FontFeature.tabularFigures()])),
                if (discount > 0) ...[
                  const SizedBox(width: 6),
                  Text(
                      PriceConverter.convertPrice(context, product.unitPrice),
                      maxLines: 1,
                      style: const TextStyle(
                          fontSize: 10.5,
                          color: SigmaCare.muted,
                          decoration: TextDecoration.lineThrough,
                          decorationColor: SigmaCare.muted)),
                ],
              ]),
            ),
          ],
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

/// Row height for a card of [cardWidth]: square picture, name line and price line.
double sigmaRailHeight(double cardWidth) => cardWidth + 50;
