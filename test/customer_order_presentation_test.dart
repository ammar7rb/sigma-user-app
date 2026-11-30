import 'package:flutter_sixvalley_ecommerce/features/address/domain/models/address_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/order/domain/models/order_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('checkout and shipment parsing keeps API status and decimal amounts', () {
    const steps = [
      {'label': 'قيد المراجعة', 'done': true},
      {'label': 'في الطريق للتسليم', 'current': true},
    ];
    final order = Orders.fromJson({
      'order_amount': '375.00',
      'shipping_cost': 75,
      'customer_status_label': 'في الطريق للتسليم',
      'customer_payment_status_label': 'مدفوع',
      'tracking_steps': steps,
      'shipments': [
        {
          'number': 1,
          'customer_status_label': 'في الطريق للتسليم',
          'tracking_steps': steps,
          'items': [{'name': 'QA product', 'qty': 2}],
        },
      ],
    });

    expect(order.orderAmount, 375);
    expect(order.shippingCost, 75);
    expect(order.discountAmount, 0);
    expect(order.customerPaymentStatusLabel, 'مدفوع');
    expect(order.trackingSteps.last.current, isTrue);
    expect(order.shipments.single.items.single.quantity, '2');
    expect(order.shipments.single.steps.first.done, isTrue);
  });

  test('a website address keeps the shared address fields in the app', () {
    final address = AddressModel.fromJson({
      'id': 1, 'address_type': 'office', 'is_billing': 0,
      'state': 'القاهرة', 'city': 'نصر', 'district': 'حي', 'area': 'منطقة',
      'street': 'الشارع', 'building_number': '12', 'floor': '3',
      'landmark': 'علامة', 'zip': '12345', 'company_details': 'تفاصيل',
      'address': 'ملاحظات',
    });
    expect(address.toJson(), containsPair('address_type', 'office'));
    expect(address.toJson(), containsPair('is_billing', false));
    expect(address.toJson(), containsPair('floor', '3'));
    expect(address.toJson(), containsPair('zip', '12345'));
    expect(address.toJson(), containsPair('company_details', 'تفاصيل'));
    expect(address.toJson(), containsPair('address', 'ملاحظات'));
  });
}
