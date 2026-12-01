import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_app_bar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/data/datasource/remote/dio/dio_client.dart';
import 'package:flutter_sixvalley_ecommerce/di_container.dart' as di;
import 'package:flutter_sixvalley_ecommerce/features/auth/controllers/auth_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/credit_products/screens/credit_products_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/product_details/domain/models/product_details_model.dart';
import 'package:flutter_sixvalley_ecommerce/helper/route_healper.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_care_tokens.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_icons.dart';
import 'package:provider/provider.dart';

class CustomerProductActions extends StatelessWidget {
  final ProductDetailsModel product;
  const CustomerProductActions({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final ar = Directionality.of(context) == TextDirection.rtl;
    final signedIn = context.watch<AuthController>().isLoggedIn();
    final tiles = <Widget>[
      if (!product.isMedicalDevice)
        _ActionTile(
          icon: SigmaIcons.creditCard2Front,
          color: SigmaCare.primary,
          title: ar ? 'اشترِ الآن وادفع لاحقًا' : 'Buy now, pay later',
          subtitle: ar ? 'اطلب تقسيط هذا المنتج' : 'Ask for instalments',
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => const CreditProductsScreen(),
          )),
        ),
      _ActionTile(
        icon: SigmaIcons.exclamationCircle,
        color: SigmaCare.warning,
        title: ar ? 'هل لديك مشكلة مع هذا المنتج؟' : 'A problem with this product?',
        subtitle: ar ? 'أرسل بلاغًا للدعم الفني' : 'Send a report to support',
        onTap: () {
          if (!signedIn) {
            RouterHelper.getLoginRoute(action: RouteAction.push);
            return;
          }
          Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => _ProductReportScreen(product: product),
          ));
        },
      ),
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          for (var i = 0; i < tiles.length; i++) ...[
            if (i > 0) const SizedBox(width: 12),
            Expanded(child: tiles[i]),
          ],
        ]),
      ),
    );
  }
}

/// Icon card: tinted circle, title and a one-line hint.
class _ActionTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _ActionTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Material(
        color: Theme.of(context).cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SigmaCare.radiusCard),
          side: const BorderSide(color: SigmaCare.subtleBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .10),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 19, color: color),
              ),
              const SizedBox(height: 10),
              Text(title,
                  style: const TextStyle(
                      fontSize: 13,
                      height: 1.4,
                      fontWeight: FontWeight.w700,
                      color: SigmaCare.ink)),
              const SizedBox(height: 2),
              Text(subtitle,
                  style: const TextStyle(fontSize: 11.5, color: SigmaCare.muted)),
            ]),
          ),
        ),
      );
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
