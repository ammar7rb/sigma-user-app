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
    return Material(
      color: SigmaCare.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SigmaCare.radiusShelf),
        side: const BorderSide(color: SigmaCare.subtleBorder, width: .8),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: _open,
        highlightColor: SigmaCare.primaryLight,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: horizontal
              ? Row(children: [
                  SizedBox(width: 112, child: picture),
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
                      const SizedBox(height: SigmaCare.space12),
                      if (box.hasBoundedHeight)
                        Expanded(child: summary(true))
                      else
                        summary(false),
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
          borderRadius: BorderRadius.circular(SigmaCare.radiusProduct),
          child: Stack(fit: StackFit.expand, children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(SigmaCare.radiusField),
                child: CustomImageWidget(
                    image: product.thumbnailFullUrl?.path ?? '',
                    fit: BoxFit.contain),
              ),
            ),
            if (discountLabel != null)
              PositionedDirectional(
                top: 8,
                start: 8,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                      color: SigmaCare.primary,
                      borderRadius: BorderRadius.circular(7)),
                  child: Text(discountLabel!,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w600)),
                ),
              ),
            PositionedDirectional(
              top: 8,
              end: 8,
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
                      const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                  color: const Color(0xCC172942),
                  child: Text(soldOutLabel,
                      textAlign: TextAlign.center,
                      style:
                          const TextStyle(color: Colors.white, fontSize: 11)),
                ),
              ),
          ]),
        ),
      );
}

class _Summary extends StatelessWidget {
  /// True when the card has a fixed height: the cart button is pushed to the bottom.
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
    return Column(
      mainAxisSize: fill ? MainAxisSize.max : MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 42,
          child: Text(product.name ?? '',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontSize: 13,
                  height: 1.6,
                  fontWeight: FontWeight.w600,
                  color: SigmaCare.ink)),
        ),
        const SizedBox(height: 10),
        Wrap(crossAxisAlignment: WrapCrossAlignment.end, spacing: 6, children: [
          if (discount > 0)
            Text(PriceConverter.convertPrice(context, product.unitPrice),
                style: const TextStyle(
                    fontSize: 11,
                    color: SigmaCare.muted,
                    decoration: TextDecoration.lineThrough,
                    decorationColor: SigmaCare.muted)),
          Text(
              PriceConverter.convertPrice(context, product.unitPrice,
                  discount: discount > 0 ? discount : null,
                  discountType: discount > 0 ? discountType : null),
              style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: SigmaCare.primary,
                  fontFeatures: [FontFeature.tabularFigures()])),
        ]),
        if (average > 0) ...[
          const SizedBox(height: SigmaCare.space4),
          Row(children: [
            for (var i = 1; i <= 5; i++)
              Icon(
                  i <= average
                      ? SigmaIcons.starFill
                      : (i - average < 1
                          ? SigmaIcons.starHalf
                          : SigmaIcons.star),
                  size: 12,
                  color: SigmaCare.gold),
            const SizedBox(width: 6),
            Text('(${product.reviewCount ?? 0})',
                style: const TextStyle(fontSize: 11, color: SigmaCare.muted)),
          ]),
        ],
        if (fill) const Spacer() else const SizedBox(height: 10),
        SizedBox(
          height: 42,
          child: OutlinedButton(
            onPressed: soldOut ? null : onAddToCart,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              backgroundColor: soldOut ? SigmaCare.page : SigmaCare.surface,
              foregroundColor: SigmaCare.primary,
              disabledForegroundColor: SigmaCare.muted,
              side: BorderSide(
                  color: soldOut ? SigmaCare.border : SigmaCare.primary,
                  width: 1.2),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(SigmaCare.radiusControl)),
              textStyle: const TextStyle(
                  fontFamily: SigmaCare.fontFamily,
                  fontSize: 13,
                  fontWeight: FontWeight.w700),
            ),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Flexible(
                  child: Text(cartLabel,
                      maxLines: 1, overflow: TextOverflow.ellipsis)),
              const SizedBox(width: 6),
              const Icon(SigmaIcons.cart3, size: 16),
            ]),
          ),
        ),
      ],
    );
  }
}

/// White 36px circle with a primary icon, like `.product__actions a` on the website.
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
                width: 36,
                height: 36,
                child: Icon(icon, size: 15, color: SigmaCare.primary)),
          ),
        ),
      );
}

/// Card width in horizontal rows. On phones two cards fit beside each other,
/// as on the website (164px on a 375px screen); wider screens use 176 / 196px.
double sigmaRailCardWidth(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width;
  if (width < 576) return ((width - 44) / 2).clamp(150.0, 200.0);
  return width < 900 ? 176 : 196;
}

/// Row height for a card of [cardWidth]: square picture, two-line name, price, stars and the cart button.
double sigmaRailHeight(double cardWidth) => cardWidth + 170;
