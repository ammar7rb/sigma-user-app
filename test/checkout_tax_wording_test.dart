import 'package:flutter_sixvalley_ecommerce/features/cart/domain/models/cart_model.dart';
import 'package:flutter_sixvalley_ecommerce/helper/cart_healper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('sales and shipping tax remain separate for checked cart lines', () {
    CartModel line({required bool checked, double? sales, double? shipping}) =>
        CartModel.fromJson({
          'product_id': 1, 'seller_id': 0, 'price': 100.0, 'quantity': 1,
          'discount': 0.0, 'tax': 0.0, 'is_checked': checked ? 1 : 0,
          'applied_tax': sales, 'shipping_cost_tax': shipping,
        });
    final cart = [
      line(checked: true, sales: 10, shipping: 3),
      line(checked: true, shipping: 2),
      line(checked: false, sales: 200, shipping: 100),
    ];

    final helper = CartHelper();
    expect(helper.vatTaxBreakdown(cart), (sales: 10.0, shipping: 5.0, total: 15.0));
    expect(helper.calculateVatTax(cart), 15.0);
    expect(helper.calculateVatTax(null), 0.0);
  });
}
