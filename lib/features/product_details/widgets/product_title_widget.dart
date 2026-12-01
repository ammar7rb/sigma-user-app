import 'package:flutter_sixvalley_ecommerce/theme/sigma_care_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_directionality_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/controllers/product_details_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/domain/models/product_details_model.dart';
import 'package:flutter_sixvalley_ecommerce/helper/color_helper.dart';
import 'package:flutter_sixvalley_ecommerce/helper/price_converter.dart';
import 'package:flutter_sixvalley_ecommerce/helper/product_helper.dart';
import 'package:flutter_sixvalley_ecommerce/localization/app_localization.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:provider/provider.dart';

class ProductTitleWidget extends StatelessWidget {
  final ProductDetailsModel? productModel;
  const ProductTitleWidget({super.key, required this.productModel});

  @override
  Widget build(BuildContext context) {
    ({double? end, double? start})? priceRange =
        ProductHelper.getProductPriceRange(productModel);
    double? startingPrice = priceRange.start;
    double? endingPrice = priceRange.end;

    return productModel != null
        ? Container(
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(SigmaCare.radiusShelf),
              border: Border.all(color: SigmaCare.subtleBorder),
            ),
            child: Consumer<ProductDetailsController>(
              builder: (context, details, child) {
                return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        productModel!.name ?? '',
                        style: textBold.copyWith(
                            fontSize: 19,
                            height: 1.45,
                            color: SigmaCare.ink),
                      ),
                      const SizedBox(height: 10),
                      _StockPill(product: productModel!),
                      const SizedBox(height: 14),

                      // Price block: current price large, old price beside it,
                      // on a light blue band.
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        decoration: BoxDecoration(
                          color: SigmaCare.primaryLight,
                          borderRadius:
                              BorderRadius.circular(SigmaCare.radiusCard),
                        ),
                        child: Wrap(
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 10,
                          runSpacing: 4,
                          children: [
                            CustomDirectionalityWidget(
                              child: Text(
                                '${startingPrice != null ? PriceConverter.convertPrice(
                                    context,
                                    startingPrice,
                                    discount: (productModel?.clearanceSale
                                                    ?.discountAmount ??
                                                0) >
                                            0
                                        ? productModel
                                            ?.clearanceSale?.discountAmount
                                        : productModel?.discount,
                                    discountType: (productModel?.clearanceSale
                                                    ?.discountAmount ??
                                                0) >
                                            0
                                        ? productModel
                                            ?.clearanceSale?.discountType
                                        : productModel?.discountType,
                                  ) : ''}'
                                '${endingPrice != null ? ' - ${PriceConverter.convertPrice(
                                    context,
                                    endingPrice,
                                    discount: (productModel?.clearanceSale
                                                    ?.discountAmount ??
                                                0) >
                                            0
                                        ? productModel
                                            ?.clearanceSale?.discountAmount
                                        : productModel?.discount,
                                    discountType: (productModel?.clearanceSale
                                                    ?.discountAmount ??
                                                0) >
                                            0
                                        ? productModel
                                            ?.clearanceSale?.discountType
                                        : productModel?.discountType,
                                  )}' : ''}',
                                style: titilliumBold.copyWith(
                                  color: SigmaCare.primary,
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures()
                                  ],
                                ),
                              ),
                            ),
                            if ((productModel!.discount != null &&
                                    productModel!.discount! > 0) ||
                                (productModel!.clearanceSale != null &&
                                    productModel!
                                            .clearanceSale!.discountAmount! >
                                        0)) ...[
                              CustomDirectionalityWidget(
                                child: Text(
                                    '${PriceConverter.convertPrice(context, startingPrice)}'
                                    '${endingPrice != null ? ' - ${PriceConverter.convertPrice(context, endingPrice)}' : ''}',
                                    style: titilliumRegular.copyWith(
                                        fontSize: 13,
                                        color: SigmaCare.muted,
                                        decoration:
                                            TextDecoration.lineThrough)),
                              ),
                            ],
                          ]),
                      ),
                      const SizedBox(height: 12),

                      if ((details.orderCount ?? 0) > 0 ||
                          (details.wishCount ?? 0) > 0)
                        Padding(
                          padding: const EdgeInsets.only(
                              bottom: Dimensions.paddingSizeSmall),
                          child: Row(children: [
                            if ((details.orderCount ?? 0) > 0)
                              Text(
                                  '${details.orderCount} ${getTranslated('orders', context)}',
                                  style: textRegular.copyWith(
                                      color: Theme.of(context).hintColor)),
                            if ((details.orderCount ?? 0) > 0 &&
                                (details.wishCount ?? 0) > 0)
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 8),
                                child: Text('•'),
                              ),
                            if ((details.wishCount ?? 0) > 0)
                              Text(
                                  '${details.wishCount} ${getTranslated('wish_listed', context)}',
                                  style: textRegular.copyWith(
                                      color: Theme.of(context).hintColor)),
                          ]),
                        ),

                      if (_isVariationAvailable()) ...[
                        Text(
                          '${getTranslated('available', context)}',
                          style: titilliumRegular.copyWith(
                              fontSize: Dimensions.fontSizeLarge),
                        ),
                        const SizedBox(height: Dimensions.paddingSizeSmall),
                      ],

                      /// Available color
                      productModel!.colors != null &&
                              productModel!.colors!.isNotEmpty
                          ? Row(children: [
                              Text('${getTranslated('color', context)} : ',
                                  style: titilliumRegular.copyWith(
                                    fontSize: Dimensions.fontSizeLarge,
                                    color: Theme.of(context)
                                        .textTheme
                                        .bodyLarge
                                        ?.color,
                                  )),
                              const SizedBox(
                                  width: Dimensions.paddingSizeExtraSmall),
                              Expanded(
                                  child: SizedBox(
                                      height: Dimensions.paddingSizeLarge,
                                      child: ListView.separated(
                                        itemCount: productModel!.colors!.length,
                                        scrollDirection: Axis.horizontal,
                                        itemBuilder: (context, index) {
                                          return Center(
                                              child: Container(
                                            decoration: BoxDecoration(
                                                borderRadius: BorderRadius
                                                    .circular(Dimensions
                                                        .paddingSizeExtraSmall)),
                                            child: Container(
                                              width: Dimensions
                                                  .marginSizeAuthSmall,
                                              alignment: Alignment.center,
                                              decoration: BoxDecoration(
                                                  color: ColorHelper
                                                      .hexCodeToColor(
                                                          productModel
                                                              ?.colors?[index]
                                                              .code),
                                                  borderRadius: BorderRadius
                                                      .circular(Dimensions
                                                          .paddingSizeExtraExtraSmall)),
                                            ),
                                          ));
                                        },
                                        separatorBuilder: (BuildContext context,
                                                int index) =>
                                            const SizedBox(
                                                width: Dimensions
                                                    .paddingSizeDefaultAddress),
                                      ))),
                            ])
                          : const SizedBox(),

                      productModel!.colors != null &&
                              productModel!.colors!.isNotEmpty
                          ? const SizedBox(height: Dimensions.paddingSizeSmall)
                          : const SizedBox(),

                      productModel!.choiceOptions != null &&
                              productModel!.choiceOptions!.isNotEmpty
                          ? ListView.builder(
                              shrinkWrap: true,
                              itemCount: productModel!.choiceOptions!.length,
                              physics: const NeverScrollableScrollPhysics(),
                              itemBuilder: (context, index) {
                                return Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                        '${productModel!.choiceOptions![index].title?.toCapitalized()} : ',
                                        style: titilliumRegular.copyWith(
                                          fontSize: Dimensions.fontSizeLarge,
                                          color: Theme.of(context)
                                              .textTheme
                                              .bodyLarge
                                              ?.color,
                                        )),
                                    const SizedBox(
                                        width:
                                            Dimensions.paddingSizeExtraSmall),
                                    Expanded(
                                        child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical:
                                              Dimensions.paddingSizeSmall),
                                      child: SizedBox(
                                          height:
                                              Dimensions.paddingSizeExtraLarge,
                                          child: ListView.separated(
                                            scrollDirection: Axis.horizontal,
                                            itemCount: productModel!
                                                .choiceOptions![index]
                                                .options!
                                                .length,
                                            itemBuilder: (context, i) {
                                              return Container(
                                                alignment: Alignment.center,
                                                padding: const EdgeInsets
                                                    .symmetric(
                                                    vertical: Dimensions
                                                        .paddingSizeExtraExtraSmall,
                                                    horizontal: Dimensions
                                                        .paddingSizeSmall),
                                                decoration: BoxDecoration(
                                                  color: Theme.of(context)
                                                      .hintColor
                                                      .withValues(alpha: 0.125),
                                                  borderRadius: BorderRadius
                                                      .circular(Dimensions
                                                          .paddingSizeExtraExtraSmall),
                                                ),
                                                child: Text(
                                                  productModel!
                                                      .choiceOptions![index]
                                                      .options![i]
                                                      .trim(),
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  maxLines: 1,
                                                  style: textRegular.copyWith(
                                                    fontSize: Dimensions
                                                        .fontSizeSmall,
                                                    color: Theme.of(context)
                                                        .textTheme
                                                        .bodyLarge
                                                        ?.color,
                                                  ),
                                                ),
                                              );
                                            },
                                            separatorBuilder: (BuildContext
                                                        context,
                                                    int index) =>
                                                const SizedBox(
                                                    width: Dimensions
                                                        .paddingSizeDefaultAddress),
                                          )),
                                    )),
                                  ],
                                );
                              },
                            )
                          : const SizedBox(),
                    ]);
              },
            ),
          )
        : const SizedBox();
  }

  bool _isVariationAvailable() =>
      ((productModel!.colors != null && productModel!.colors!.isNotEmpty) &&
          productModel!.choiceOptions != null &&
          productModel!.choiceOptions!.isNotEmpty);
}

/// "Available · 100 left" in green, or "Out of stock" in red.
class _StockPill extends StatelessWidget {
  final ProductDetailsModel product;
  const _StockPill({required this.product});

  @override
  Widget build(BuildContext context) {
    final stock = product.currentStock;
    if (product.productType == 'digital' || stock == null) {
      return const SizedBox.shrink();
    }
    final ar = Directionality.of(context) == TextDirection.rtl;
    final available = stock > 0;
    final color = available ? SigmaCare.success : SigmaCare.danger;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: .08),
          borderRadius: BorderRadius.circular(SigmaCare.radiusPill),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(available ? Icons.check_circle_rounded : Icons.cancel_rounded,
              size: 14, color: color),
          const SizedBox(width: 5),
          Text(
              available
                  ? (ar
                      ? 'متوفر · المتبقي من المخزون \u2066$stock\u2069'
                      : 'In stock · \u2066$stock\u2069 left')
                  : (ar ? 'غير متوفر حاليًا' : 'Out of stock'),
              style: TextStyle(
                  fontSize: 12, fontWeight: FontWeight.w600, color: color)),
        ]),
      ),
    );
  }
}
