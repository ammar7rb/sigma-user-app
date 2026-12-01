import 'package:flutter_sixvalley_ecommerce/features/cart/domain/models/cart_model.dart';

class CartHelper {
  double calculateVatTax(List<CartModel>? cartList) {
    return (cartList ?? const <CartModel>[])
        .where((cart) => cart.isChecked == true)
        .fold(0.0, (total, cart) => total + (cart.appliedTax ?? 0));
  }

  bool hasPhysical(List<List<CartModel>> cartProductList) {
    for (CartModel cart in cartProductList[0]) {
      if (cart.productType == 'physical' && cart.isChecked!) {
        return true;
      }
    }
    return false;
  }
}
