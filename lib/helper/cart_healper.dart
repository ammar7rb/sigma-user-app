import 'package:flutter_sixvalley_ecommerce/features/cart/domain/models/cart_model.dart';

class CartHelper {
  ({double sales, double shipping, double total}) vatTaxBreakdown(List<CartModel>? cartList) {
    var sales = 0.0;
    var shipping = 0.0;
    var total = 0.0;
    for (final cart in cartList ?? const <CartModel>[]) {
      if (cart.isChecked != true) continue;
      sales += cart.appliedTax ?? 0;
      shipping += cart.shippingCostTax ?? 0;
      total += cart.appliedTax ?? 0;
      total += cart.shippingCostTax ?? 0;
    }
    return (sales: sales, shipping: shipping, total: total);
  }

  double calculateVatTax(List<CartModel>? cartList) => vatTaxBreakdown(cartList).total;

  bool hasPhysical(List<List<CartModel>> cartProductList) {
    for (CartModel cart in cartProductList[0]) {
      if (cart.productType == 'physical' && cart.isChecked!) {
        return true;
      }
    }
    return false;
  }
}
