import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_app_bar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/data/datasource/remote/dio/dio_client.dart';
import 'package:flutter_sixvalley_ecommerce/di_container.dart' as di;
import 'package:flutter_sixvalley_ecommerce/features/order/widgets/customer_order_progress.dart';
import 'package:flutter_sixvalley_ecommerce/helper/egypt_phone_helper.dart';

class GuestTrackOrderScreen extends StatelessWidget {
  final String? orderId;
  final String? phone;
  const GuestTrackOrderScreen({super.key, this.orderId, this.phone});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: CustomAppBar(title: getTranslated('orders_track', context)!),
    body: GuestOrderTrackingForm(orderId: orderId, phone: phone),
  );
}

class GuestOrderTrackingForm extends StatefulWidget {
  final String? orderId;
  final String? phone;
  const GuestOrderTrackingForm({super.key, this.orderId, this.phone});

  @override
  State<GuestOrderTrackingForm> createState() => _GuestOrderTrackingFormState();
}

class _GuestOrderTrackingFormState extends State<GuestOrderTrackingForm> {
  final _form = GlobalKey<FormState>();
  late final _order = TextEditingController(text: widget.orderId);
  late final _phone = TextEditingController(text: EgyptPhoneHelper.normalizeLocal(widget.phone ?? ''));
  bool _busy = false;
  String? _error;
  String? _status;
  List<CustomerTrackingStage> _stages = const [];

  String _copy(String ar, String en) =>
      Directionality.of(context) == TextDirection.rtl ? ar : en;

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
      _status = null;
    });
    try {
      final response = await di.sl<DioClient>().post('/api/v1/order/customer-status', data: {
        'order_id': int.parse(EgyptPhoneHelper.digitsOnly(_order.text)),
        'phone_number': EgyptPhoneHelper.toInternational(_phone.text),
      });
      if (!mounted) return;
      final data = response.data as Map;
      setState(() {
        _status = data['customer_status_label']?.toString();
        _stages = CustomerTrackingStage.fromJson(data['tracking_steps']);
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error is DioException && error.response?.statusCode == 404
          ? _copy('راجع رقم الطلب ورقم الموبايل.', 'Check the order number and mobile number.')
          : _copy('تعذّر تتبع الطلب. حاول تاني.', 'Could not track the order. Try again.'));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _order.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 600),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _order,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: _copy('رقم الطلب', 'Order number')),
                  validator: (v) => (int.tryParse(EgyptPhoneHelper.digitsOnly(v ?? '')) ?? 0) < 1
                      ? _copy('اكتب رقم طلب صحيح', 'Enter a valid order number') : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  textDirection: TextDirection.ltr,
                  inputFormatters: EgyptPhoneHelper.inputFormatters,
                  decoration: InputDecoration(labelText: _copy('رقم الموبايل', 'Mobile number')),
                  validator: (v) => !EgyptPhoneHelper.isValidLocal(v ?? '')
                      ? _copy('اكتب رقم موبايل مصري صحيح', 'Enter a valid Egyptian mobile number') : null,
                  onFieldSubmitted: (_) => _submit(),
                ),
                const SizedBox(height: 16),
                FilledButton(onPressed: _busy ? null : _submit,
                  child: Text(_copy('تتبع الطلب', 'Track order'))),
              ],
            ),
          ),
          if (_busy) const LinearProgressIndicator(),
          if (_error != null) Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
          if (_status != null) ...[
            const SizedBox(height: 16),
            Text(_status!, style: Theme.of(context).textTheme.titleLarge, semanticsLabel: _status),
            CustomerOrderProgress(stages: _stages),
          ],
        ],
      ),
    ),
  );
}
