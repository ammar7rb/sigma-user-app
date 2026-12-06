import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/features/cart/controllers/cart_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/cart/domain/models/cart_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/widgets/min_order_quanty_widget.dart';
import 'package:flutter_sixvalley_ecommerce/helper/price_converter.dart';
import 'package:flutter_sixvalley_ecommerce/helper/route_healper.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_image_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/show_custom_snakbar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_care_tokens.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_icons.dart';
import 'package:provider/provider.dart';

/// One cart line: photo, name, price, a quantity stepper and a delete button.
class CartWidget extends StatelessWidget {
  final CartModel? cartModel;
  final int index;
  final bool fromCheckout;
  final Color highLightColor;
  final bool isValidate;
  const CartWidget({
    super.key,
    this.cartModel,
    required this.index,
    required this.fromCheckout,
    required this.highLightColor,
    required this.isValidate,
  });

  @override
  Widget build(BuildContext context) {
    final cart = cartModel;
    if (cart == null) return const SizedBox.shrink();
    final minOrderQty = (cart.productInfo?.minimumOrderQty ?? 0) > 1 &&
        (cart.quantity == null ||
            (cart.quantity ?? 0) < (cart.productInfo?.minimumOrderQty ?? 1));
    final closed = cart.shop != null &&
        (cart.shop?.temporaryClose ?? false) | (cart.shop?.vacationStatus ?? false);
    final outOfStock = (cart.quantity ?? 0) > (cart.productInfo?.totalCurrentStock ?? 0) &&
        cart.productType == 'physical';
    final hasDiscount = (cart.discount ?? 0) > 0;
    final hasError = isValidate && (cart.isChecked ?? false) && minOrderQty;

    return Consumer<CartController>(builder: (context, cartProvider, _) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: SigmaCare.surface,
            borderRadius: BorderRadius.circular(SigmaCare.radiusHero),
            border: Border.all(
                color: hasError ? SigmaCare.danger : SigmaCare.subtleBorder),
          ),
          child: Column(children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _CartProductImageWidget(cartModel: cart),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: () => RouterHelper.getProductDetailsRoute(
                            action: RouteAction.push,
                            productId: cart.productId,
                            slug: cart.slug),
                        child: Text(cart.name ?? '',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                                fontSize: 14,
                                height: 1.4,
                                fontWeight: FontWeight.w700,
                                color: closed ? SigmaCare.muted : SigmaCare.ink)),
                      ),
                      if ((cart.variant ?? '').isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(cart.variant!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 12, color: SigmaCare.muted)),
                      ],
                      const SizedBox(height: 6),
                      Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 8,
                          children: [
                            Text(
                              PriceConverter.convertPrice(context, cart.price,
                                  discount: cart.discount,
                                  discountType: 'amount'),
                              style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: SigmaCare.primary),
                            ),
                            if (hasDiscount)
                              Text(
                                PriceConverter.convertPrice(context, cart.price),
                                style: const TextStyle(
                                    fontSize: 12,
                                    color: SigmaCare.muted,
                                    decoration: TextDecoration.lineThrough),
                              ),
                          ]),
                      if (outOfStock) ...[
                        const SizedBox(height: 4),
                        Text(getTranslated('out_of_stock', context) ?? '',
                            style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: SigmaCare.danger)),
                      ],
                    ]),
              ),
            ]),
            MinOrderQuantityWidget(
                minOrderQty: cart.productInfo?.minimumOrderQty ?? 1,
                currentQty: cart.quantity),
            const SizedBox(height: 10),
            Row(children: [
              _CartQuantityControlsWidget(cartModel: cart, index: index),
              const Spacer(),
              InkWell(
                borderRadius: BorderRadius.circular(SigmaCare.radiusControl),
                onTap: () => cartProvider.removeFromCartAPI(cart.id, index),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(SigmaIcons.trash3,
                        size: 16, color: SigmaCare.danger),
                    const SizedBox(width: 6),
                    Text(getTranslated('delete', context) ?? '',
                        style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: SigmaCare.danger)),
                  ]),
                ),
              ),
            ]),
          ]),
        ),
      );
    });
  }
}

class _CartQuantityControlsWidget extends StatelessWidget {
  final CartModel? cartModel;
  final int index;
  const _CartQuantityControlsWidget(
      {required this.cartModel, required this.index});

  @override
  Widget build(BuildContext context) {
    final cart = cartModel!;
    final quantity = cart.quantity ?? 1;
    final minQty = cart.productInfo?.minimumOrderQty ?? 1;
    final maxQty = cart.productInfo?.totalCurrentStock;
    final digital = cart.productType == 'digital';
    final provider = context.read<CartController>();

    Widget button(bool increment, bool busy) {
      final disabled = !increment && quantity <= minQty;
      return SizedBox(
        width: 36,
        height: 36,
        child: busy
            ? const Padding(
                padding: EdgeInsets.all(10),
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: SigmaCare.primary))
            : Material(
                color: increment
                    ? SigmaCare.primary
                    : SigmaCare.surface,
                shape: CircleBorder(
                    side: BorderSide(
                        color: increment
                            ? SigmaCare.primary
                            : (disabled ? SigmaCare.border : SigmaCare.primary))),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () {
                    if (!increment && quantity > minQty) {
                      provider.updateCartProductQuantity(
                          cart.id, quantity - 1, context, false, index);
                    } else if (increment &&
                        (digital || (maxQty != null && quantity < maxQty))) {
                      provider.updateCartProductQuantity(
                          cart.id, quantity + 1, context, true, index);
                    } else if (increment) {
                      showCustomSnackBarWidget(
                          getTranslated('out_of_stock', context), context,
                          snackBarType: SnackBarType.warning);
                    }
                  },
                  child: Icon(increment ? SigmaIcons.plusLg : SigmaIcons.dashLg,
                      size: 15,
                      color: increment
                          ? Colors.white
                          : (disabled ? SigmaCare.border : SigmaCare.primary)),
                ),
              ),
      );
    }

    return Directionality(
      textDirection: TextDirection.ltr,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: SigmaCare.productSurface,
          borderRadius: BorderRadius.circular(SigmaCare.radiusPill),
          border: Border.all(color: SigmaCare.subtleBorder),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          button(false, cart.decrement ?? false),
          SizedBox(
            width: 44,
            child: Text('⁦$quantity⁩',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: SigmaCare.ink)),
          ),
          button(true, cart.increment ?? false),
        ]),
      ),
    );
  }
}

class _CartProductImageWidget extends StatelessWidget {
  final CartModel? cartModel;
  const _CartProductImageWidget({required this.cartModel});

  @override
  Widget build(BuildContext context) {
    final unavailable = cartModel?.isProductAvailable == 0;
    return InkWell(
      onTap: () => RouterHelper.getProductDetailsRoute(
          action: RouteAction.push,
          productId: cartModel?.productId,
          slug: cartModel?.slug),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(SigmaCare.radiusCard),
        child: Stack(children: [
          Container(
            width: 84,
            height: 84,
            color: SigmaCare.productSurface,
            child: CustomImageWidget(
              image: '${cartModel?.productInfo?.thumbnailFullUrl?.path}',
              height: 84,
              width: 84,
            ),
          ),
          if (unavailable)
            Container(
              width: 84,
              height: 84,
              color: Colors.black.withValues(alpha: 0.5),
              alignment: Alignment.center,
              child: Text(getTranslated('not_available', context) ?? '',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white, fontSize: 12)),
            ),
        ]),
      ),
    );
  }
}
