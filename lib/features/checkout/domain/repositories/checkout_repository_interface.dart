import 'package:flutter_sixvalley_ecommerce/interface/repo_interface.dart';

abstract class CheckoutRepositoryInterface implements RepositoryInterface{

  Future<dynamic> cashOnDeliveryPlaceOrder({
    String? addressID,
    String? billingAddressId,
    String? orderNote,
    bool? isCheckCreateAccount,
    String? password,
    double? cashChangeAmount,
    String? currentCurrencyCode,
  });

  Future<dynamic> offlinePaymentPlaceOrder(String? addressID, String? billingAddressId, String? orderNote, List <String?> typeKey, List<String> typeValue, int? id, String name, String? paymentNote, bool? isCheckCreateAccount, String? password, String? imagePath);

  Future<dynamic> walletPaymentPlaceOrder(String? addressID, String? billingAddressId, String? orderNote, bool? isCheckCreateAccount, String? password);

  Future<dynamic> digitalPaymentPlaceOrder(String? orderNote, String? customerId, String? addressId, String? billingAddressId, String? paymentMethod, bool? isCheckCreateAccount, String? password);

  Future<dynamic> offlinePaymentList();

  
}
