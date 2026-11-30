import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_app_bar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/data/datasource/remote/dio/dio_client.dart';
import 'package:flutter_sixvalley_ecommerce/di_container.dart' as di;
import 'package:flutter_sixvalley_ecommerce/features/auth/controllers/auth_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/credit_products/screens/credit_products_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/domain/models/product_details_model.dart';
import 'package:flutter_sixvalley_ecommerce/helper/route_healper.dart';
import 'package:provider/provider.dart';

class CustomerProductActions extends StatelessWidget {
  final ProductDetailsModel product;
  const CustomerProductActions({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final ar = Directionality.of(context) == TextDirection.rtl;
    final signedIn = context.watch<AuthController>().isLoggedIn();
    final stock = product.currentStock;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (stock != null && product.productType != 'digital')
            Text((ar ? 'المتبقي من المخزون ' : 'Stock remaining ') + stock.toString(),
              style: Theme.of(context).textTheme.titleSmall),
          if (!product.isMedicalDevice)
            TextButton.icon(
              icon: const Icon(Icons.credit_card_outlined),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => const CreditProductsScreen(),
              )),
              label: Text(ar ? 'اشترِ الآن وادفع لاحقًا' : 'Buy now, pay later'),
            ),
          TextButton.icon(
            icon: const Icon(Icons.support_agent),
            label: Text(ar ? 'تواصل مع الإدارة' : 'Contact administration'),
            onPressed: () => signedIn ? RouterHelper.getSupportTicketRoute() : RouterHelper.getContactUsScreenRoute(action: RouteAction.push),
          ),
          TextButton.icon(
            icon: const Icon(Icons.flag_outlined),
            label: Text(ar ? 'هل لديك مشكلة مع هذا المنتج؟' : 'Having a problem with this product?'),
            onPressed: () {
              if (!signedIn) {
                RouterHelper.getLoginRoute(action: RouteAction.push);
                return;
              }
              Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => _ProductReportScreen(product: product),
              ));
            },
          ),
        ],
      ),
    );
  }
}

class _ProductReportScreen extends StatefulWidget {
  final ProductDetailsModel product;
  const _ProductReportScreen({required this.product});

  @override
  State<_ProductReportScreen> createState() => _ProductReportScreenState();
}

class _ProductReportScreenState extends State<_ProductReportScreen> {
  final _form = GlobalKey<FormState>();
  final _message = TextEditingController();
  bool _busy = false;
  bool _failed = false;
  bool get _ar => Directionality.of(context) == TextDirection.rtl;

  Future<void> _send() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() { _busy = true; _failed = false; });
    final reference = widget.product.productNumber ?? '';
    final subject = (_ar ? 'بلاغ عن منتج ' : 'Product report ') + reference;
    try {
      await di.sl<DioClient>().post('/api/v1/customer/support/reports', data: {
        'subject': String.fromCharCodes(subject.runes.take(100)),
        'message': _message.text.trim(),
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(_ar ? 'تم إرسال البلاغ للدعم الفني.' : 'Report sent to support.'),
      ));
      Navigator.of(context).pop();
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: CustomAppBar(title: _ar ? 'بلاغ عن منتج' : 'Product report'),
    body: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(widget.product.name ?? '', style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              TextFormField(
                enabled: !_busy,
                controller: _message,
                minLines: 3,
                maxLines: 6,
                maxLength: 5000,
                decoration: InputDecoration(labelText: _ar ? 'وصف المشكلة' : 'Describe the problem'),
                validator: (value) => (value?.trim().length ?? 0) < 3
                    ? (_ar ? 'اكتب ٣ حروف على الأقل' : 'Enter at least 3 characters') : null,
              ),
              if (_failed) Text(_ar ? 'تعذّر إرسال البلاغ. حاول تاني.' : 'Could not send the report. Try again.',
                style: TextStyle(color: Theme.of(context).colorScheme.error)),
              FilledButton(onPressed: _busy ? null : _send, child: Text(_ar ? 'إرسال البلاغ' : 'Send report')),
              if (_busy) const LinearProgressIndicator(),
            ],
          ),
        ),
      ),
    ),
  );
}
