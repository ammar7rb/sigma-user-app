import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:provider/provider.dart';
import 'package:flutter_sixvalley_ecommerce/di_container.dart' as di;
import 'package:flutter_sixvalley_ecommerce/data/datasource/remote/dio/dio_client.dart';
import 'package:flutter_sixvalley_ecommerce/features/order_details/controllers/order_details_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/order/screens/order_payment_retry_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/features/order/domain/models/order_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/subscription/screens/monthly_subscription_screen.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_constants.dart';

class CustomerOrderState extends StatelessWidget {
  final Orders order;
  const CustomerOrderState({super.key, required this.order});

  static const _cancellable = ['pending', 'confirmed', 'processing', 'out_for_delivery'];

  Future<void> _refresh(BuildContext context) =>
      context.read<OrderDetailsController>().getOrderFromOrderId(order.id.toString());

  /// One cancel action for the whole order (every vendor shipment of the checkout).
  Future<void> _cancelWholeOrder(BuildContext context, {required bool withRefund}) async {
    final confirm = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
              title: const Text('إلغاء الطلب'),
              content: Text(withRefund
                  ? 'سيُلغى الطلب بالكامل ويُطلب رد ثمن المشتريات والشحن المدفوع.'
                  : 'سيُرسل طلب إلغاء الطلب بالكامل إلى الإدارة للمراجعة.'),
              actions: [
                TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('تراجع')),
                TextButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('تأكيد الإلغاء')),
              ],
            ));
    if (confirm != true || !context.mounted) return;
    try {
      final dio = di.sl<DioClient>().dio!;
      if (withRefund) {
        await dio.post('/api/v1/customer/order/${order.id}/package-cancellation');
      } else {
        await dio.post(AppConstants.cancelOrderUri, data: {'order_id': order.id});
      }
      if (!context.mounted) return;
      await _refresh(context);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(withRefund ? 'تم طلب إلغاء الطلب ورد المبلغ.' : getTranslated('order_cancel_pending', context)!)));
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('تعذر إلغاء الطلب. حدّث الصفحة أو تواصل مع الدعم.')));
      }
    }
  }

  Widget _cancelSection(BuildContext context) {
    if (order.id == null || !_cancellable.contains(order.orderStatus)) return const SizedBox.shrink();
    if (order.customerCancelRequestStatus == 'pending') {
      return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(getTranslated('order_cancel_pending', context)!));
    }
    if (order.customerCancelRequestStatus == 'rejected') {
      return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(getTranslated('order_cancel_rejected', context)!));
    }
    final withRefund = order.purchaseEligibility?['can_cancel_for_package'] == true;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
              side: BorderSide(color: Theme.of(context).colorScheme.error)),
          onPressed: () => _cancelWholeOrder(context, withRefund: withRefund),
          icon: const Icon(Icons.cancel_outlined),
          label: const Text('إلغاء الطلب'),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (order.orderStatus == 'delivered') {
      return Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(12)),
        child: Row(children: [Icon(Icons.check_circle, color: Colors.green.shade700), const SizedBox(width: 10), Text(getTranslated('delivered', context)!, style: TextStyle(color: Colors.green.shade700, fontWeight: FontWeight.bold))]),
      );
    }
    final refund = order.purchaseEligibility?['package_refund'];
    if (refund is Map) {
      final complete = refund['status'] == 'completed';
      return Padding(padding: const EdgeInsets.all(16), child: Text(complete
          ? 'تم تسجيل رد المبلغ.'
          : getTranslated('order_refund_pending', context)!));
    }
    final shipments = order.shipmentCount > 1
        ? Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text('يُجهَّز طلبك من أكثر من تاجر ويصلك على ${order.shipmentCount} شحنات.',
                style: Theme.of(context).textTheme.bodySmall))
        : const SizedBox.shrink();
    if (order.customerFulfillmentStatus == null ||
        !['pending', 'confirmed', 'processing'].contains(order.orderStatus)) {
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [shipments, _cancelSection(context)]);
    }
    final reasons = order.customerPendingReasons
        .where((reason) => reason != 'account_activation')
        .toList();
    final preparing =
        reasons.isEmpty || order.customerFulfillmentStatus == 'preparing';
    const labels = {
      'order_payment_rejected': 'إعادة تقديم إثبات الدفع بعد رفضه',
      'order_payment_review': 'الدفع قيد المراجعة',
      'monthly_subscription': 'اختيار باقة لاستكمال الطلب',
      'administrative_freeze': 'مراجعة القيود الإدارية',
    };
    // Payment under review is said once, in short words.
    final underReview = order.purchaseEligibility?['stage'] == 'payment_under_review' ||
        (reasons.length == 1 && reasons.first == 'order_payment_review');
    final message = underReview
        ? 'الدفع قيد المراجعة'
        : (order.purchaseEligibility?['message'] as String?) ??
            (preparing ? 'قيد التجهيز' : 'الطلب بانتظار ${reasons.map((e) => labels[e] ?? e).join(' و')}');
    final colors = Theme.of(context).colorScheme;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      shipments,
      Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
            color: colors.secondaryContainer,
            borderRadius: BorderRadius.circular(12)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Icon(preparing ? Icons.inventory_2_outlined : Icons.schedule_rounded,
                color: colors.onSecondaryContainer),
            const SizedBox(width: 10),
            Expanded(
                child: Text(message,
                    style: TextStyle(
                        color: colors.onSecondaryContainer,
                        fontWeight: FontWeight.w600)))
          ]),
          if (reasons.contains('order_payment_rejected') && order.id != null)
            TextButton.icon(
                onPressed: () async {
                  final submitted = await Navigator.of(context).push<bool>(
                      MaterialPageRoute(
                          builder: (_) => OrderPaymentRetryScreen(
                              orderId: order.id!,
                              amount: order.orderAmount ?? 0)));
                  if (submitted == true && context.mounted) {
                    await _refresh(context);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('الدفع قيد المراجعة. حدّث تفاصيل الطلب لمتابعة الحالة.')));
                  }
                },
                icon: const Icon(Icons.upload_file_outlined),
                label: const Text('إعادة تقديم إثبات الدفع')),
          if (order.purchaseEligibility?['next_action'] == 'choose_package')
            TextButton.icon(
                onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                        builder: (_) => const MonthlySubscriptionScreen())),
                icon: const Icon(Icons.calendar_month_outlined),
                label: const Text('الاشتراك الشهري')),
        ]),
      ),
      _cancelSection(context),
    ]);
  }
}
