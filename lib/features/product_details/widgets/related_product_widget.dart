import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/product_shimmer_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/sigma_product_card.dart';
import 'package:flutter_sixvalley_ecommerce/features/product/controllers/product_controller.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_care_tokens.dart';
import 'package:provider/provider.dart';

/// «منتجات مماثلة» row on the product page, with the website product card.
class RelatedProductWidget extends StatelessWidget {
  const RelatedProductWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final cardWidth = sigmaRailCardWidth(context);
    return Consumer<ProductController>(builder: (context, prodProvider, child) {
      final products = prodProvider.relatedProductList;
      if (products == null) {
        return const ProductShimmer(isHomePage: false, isEnabled: true);
      }
      if (products.isEmpty) return const SizedBox();
      return SizedBox(
        height: sigmaRailHeight(cardWidth),
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: SigmaCare.space16),
          itemCount: products.length,
          separatorBuilder: (_, __) => const SizedBox(width: SigmaCare.space12),
          itemBuilder: (_, index) =>
              SizedBox(width: cardWidth, child: SigmaProductCard(product: products[index])),
        ),
      );
    });
  }
}
