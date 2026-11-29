import 'dart:convert';
import 'dart:io';

import 'package:flutter_sixvalley_ecommerce/features/product_details/domain/models/product_details_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a product without a shipping cost still opens', () {
    // A real /api/v1/products/details response whose shipping_cost is null.
    final json = jsonDecode(File('test/fixtures/product_details_without_shipping_cost.json').readAsStringSync());
    final product = ProductDetailsModel.fromJson(json);

    expect(json['shipping_cost'], isNull);
    expect(product.userId, 1);
    expect(product.unitPrice, 100);
    expect(product.shippingCost, 0);
  });
}
