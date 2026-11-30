import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/sigma_product_card.dart';
import 'package:flutter_sixvalley_ecommerce/features/product/domain/models/product_model.dart';

/// Kept for the existing grids and lists; every product now shows the
/// website card ([SigmaProductCard]).
class ProductWidget extends StatelessWidget {
  final Product productModel;
  final int productNameLine;
  final double? margin;
  const ProductWidget(
      {super.key,
      required this.productModel,
      this.productNameLine = 1,
      this.margin,
      });

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.all(margin ?? 4),
        child: SigmaProductCard(product: productModel),
      );
}
