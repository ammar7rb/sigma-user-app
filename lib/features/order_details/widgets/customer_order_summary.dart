import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_app_bar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/order/domain/models/order_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/order/widgets/customer_order_progress.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';

class CustomerOrderSummary extends StatelessWidget {
  final Orders order;
  const CustomerOrderSummary({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    final ar = Directionality.of(context) == TextDirection.rtl;
    final status = order.customerStatusLabel ?? getTranslated(order.orderStatus, context) ?? '';
    final payment = order.customerPaymentStatusLabel ?? getTranslated(order.paymentStatus, context) ?? '';
    final method = order.customerPaymentMethodLabel ?? getTranslated(order.paymentMethod, context) ?? '';

    Widget fact(String label, String value) => Card(
      margin: EdgeInsets.zero,
      child: ListTile(dense: true, title: Text(label), subtitle: Text(value)),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          fact(ar ? 'حالة الطلب' : 'Order status', status),
          const SizedBox(height: 6),
          fact(ar ? 'حالة الدفع' : 'Payment status', payment),
          const SizedBox(height: 6),
          fact(ar ? 'طريقة الدفع' : 'Payment method', method),
          if (order.shipments.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(ar ? 'شحنات الطلب' : 'Shipments', style: Theme.of(context).textTheme.titleMedium),
            for (final shipment in order.shipments)
              ListTile(
                leading: const Icon(Icons.local_shipping_outlined),
                title: Text(ar ? 'شحنة ${shipment.number}' : 'Shipment ${shipment.number}'),
                subtitle: Text(shipment.status),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => _ShipmentDetails(shipment: shipment),
                )),
              ),
          ],
        ],
      ),
    );
  }

  static void showTracking(BuildContext context, Orders order) {
    final ar = Directionality.of(context) == TextDirection.rtl;
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => Scaffold(
        appBar: CustomAppBar(title: ar ? 'تتبع الطلب' : 'Track order'),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(order.customerStatusLabel ?? getTranslated(order.orderStatus, context) ?? ''),
            CustomerOrderProgress(stages: order.trackingSteps),
          ],
        ),
      ),
    ));
  }
}

class _ShipmentDetails extends StatelessWidget {
  final CustomerShipment shipment;
  const _ShipmentDetails({required this.shipment});

  @override
  Widget build(BuildContext context) {
    final ar = Directionality.of(context) == TextDirection.rtl;
    return Scaffold(
      appBar: CustomAppBar(title: ar ? 'شحنة ${shipment.number}' : 'Shipment ${shipment.number}'),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(shipment.status, style: Theme.of(context).textTheme.titleLarge),
          CustomerOrderProgress(stages: shipment.steps),
          const Divider(),
          for (final item in shipment.items)
            ListTile(contentPadding: EdgeInsets.zero, title: Text(item.name), trailing: Text('×${item.quantity}')),
        ],
      ),
    );
  }
}
