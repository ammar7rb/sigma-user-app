import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_app_bar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_care_tokens.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_icons.dart';
import 'package:flutter_sixvalley_ecommerce/data/datasource/remote/dio/dio_client.dart';
import 'package:flutter_sixvalley_ecommerce/di_container.dart' as di;
import 'package:flutter_sixvalley_ecommerce/features/auth/controllers/auth_controller.dart';
import 'package:provider/provider.dart';

/// "اشترِ الآن وادفع لاحقًا": admin-listed credit products, credit requests,
/// the customer's request history with admin replies, and the credit-limit check.
class CreditProductsScreen extends StatefulWidget {
  const CreditProductsScreen({super.key});

  @override
  State<CreditProductsScreen> createState() => _CreditProductsScreenState();
}

class _CreditProductsScreenState extends State<CreditProductsScreen> {
  List<Map<String, dynamic>> _products = [];
  List<Map<String, dynamic>> _requests = [];
  bool _loading = true;
  bool _failed = false;
  bool _sendingLimit = false;
  final Set<int> _sending = {};

  bool get _loggedIn =>
      Provider.of<AuthController>(context, listen: false).isLoggedIn();

  String _t(String ar, String en) =>
      Directionality.of(context) == TextDirection.rtl ? ar : en;

  @override
  void initState() {
    super.initState();
    _load();
  }

  List<Map<String, dynamic>> _asList(dynamic v) => v is List
      ? v.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()
      : <Map<String, dynamic>>[];

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final dio = di.sl<DioClient>();
      final products = await dio.get('/api/v1/credit-products');
      List<Map<String, dynamic>> requests = [];
      if (_loggedIn) {
        try {
          final mine = await dio.get('/api/v1/credit-products/my-requests');
          requests = _asList(mine.data['requests']);
        } catch (_) {}
      }
      if (!mounted) return;
      setState(() {
        _products = _asList(products.data['data']);
        _requests = requests;
        _loading = false;
      });
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _failed = true;
        });
      }
    }
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  String _error(Object e) {
    try {
      final dynamic data = (e as dynamic).response?.data;
      if (data is Map && data['message'] != null) return '${data['message']}';
    } catch (_) {}
    return _t('تعذر إرسال الطلب. حاول مرة أخرى.',
        'Could not send the request. Try again.');
  }

  Future<void> _checkLimit() async {
    if (!_loggedIn) {
      _toast(_t('سجّل الدخول أولًا لإرسال طلبك.',
          'Sign in first to send your request.'));
      return;
    }
    if (_sendingLimit) return;
    setState(() => _sendingLimit = true);
    try {
      final response =
          await di.sl<DioClient>().post('/api/v1/credit-limit-request');
      _toast('${response.data['message'] ?? _t('سيتم مراجعة الحد الائتماني والتواصل معكم قريبًا.', 'We will review your credit limit and contact you soon.')}');
    } catch (e) {
      _toast(_error(e));
    } finally {
      if (mounted) setState(() => _sendingLimit = false);
    }
  }

  Future<void> _requestCredit(Map<String, dynamic> product) async {
    if (!_loggedIn) {
      _toast(_t('سجّل الدخول أولًا لإرسال طلب الائتمان.',
          'Sign in first to send a credit request.'));
      return;
    }
    final id = int.tryParse('${product['id']}') ?? 0;
    if (_sending.contains(id)) return;
    final controller = TextEditingController();
    final send = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${_t('طلب ائتمان', 'Credit request')}: ${product['name'] ?? ''}'),
        content: TextField(
          controller: controller,
          maxLength: 189,
          maxLines: 3,
          decoration: InputDecoration(
              hintText: _t('رسالة للإدارة (اختياري)',
                  'Message to the administration (optional)')),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(_t('إلغاء', 'Cancel'))),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(_t('إرسال الطلب', 'Send request'))),
        ],
      ),
    );
    final message = controller.text.trim();
    controller.dispose();
    if (send != true) return;
    setState(() => _sending.add(id));
    try {
      final response = await di.sl<DioClient>().post(
          '/api/v1/credit-products/$id/request',
          data: {if (message.isNotEmpty) 'message': message});
      _toast('${response.data['message'] ?? _t('تم إرسال طلب الائتمان.', 'Credit request sent.')}');
      await _load();
    } catch (e) {
      _toast(_error(e));
    } finally {
      if (mounted) setState(() => _sending.remove(id));
    }
  }

  String? _image(dynamic value) {
    if (value is Map && value['path'] != null) return '${value['path']}';
    if (value is String && value.isNotEmpty) return value;
    return null;
  }

  Widget _thumb(String? url) {
    final empty = Container(
        width: 76,
        height: 76,
        color: SigmaCare.productSurface,
        alignment: Alignment.center,
        child: const Icon(SigmaIcons.capsule, color: SigmaCare.muted));
    return ClipRRect(
      borderRadius: BorderRadius.circular(SigmaCare.radiusControl),
      child: url == null
          ? empty
          : CachedNetworkImage(
              imageUrl: url,
              width: 76,
              height: 76,
              fit: BoxFit.cover,
              placeholder: (_, __) => empty,
              errorWidget: (_, __, ___) => empty),
    );
  }

  BoxDecoration get _card => BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(SigmaCare.radiusProduct),
        border: Border.all(color: SigmaCare.subtleBorder),
      );

  Widget _productCard(Map<String, dynamic> p) {
    final price = double.tryParse('${p['unit_price']}') ?? 0;
    final id = int.tryParse('${p['id']}') ?? 0;
    final code = '${p['public_code'] ?? ''}';
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.all(12),
      decoration: _card,
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _thumb(_image(p['thumbnail_full_url'])),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${p['name'] ?? ''}',
                style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: SigmaCare.ink),
                maxLines: 2,
                overflow: TextOverflow.ellipsis),
            if (code.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text('${_t('كود', 'Code')}: \u2066$code\u2069',
                    style: const TextStyle(fontSize: 12, color: SigmaCare.muted)),
              ),
            const SizedBox(height: 6),
            Row(children: [
              Expanded(
                child: Text('\u2066${price.toStringAsFixed(2)} ${_t('ج.م', 'EGP')}\u2069',
                    style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: SigmaCare.primary)),
              ),
              FilledButton(
                  style: FilledButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(SigmaCare.radiusField))),
                  onPressed: _sending.contains(id) ? null : () => _requestCredit(p),
                  child: Text(_t('طلب ائتمان', 'Request credit'))),
            ]),
          ]),
        ),
      ]),
    );
  }

  Widget _requestCard(Map<String, dynamic> r) {
    final responded = r['status'] == 'responded';
    final answer = '${r['admin_response'] ?? ''}';
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.all(12),
      decoration: _card,
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _thumb(_image(r['product_thumbnail'])),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: Text('${r['product_name'] ?? _t('منتج', 'Product')}',
                    style: const TextStyle(
                        fontWeight: FontWeight.w700, color: SigmaCare.ink)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                decoration: BoxDecoration(
                  color: responded
                      ? const Color(0xFFEAF6F0)
                      : SigmaCare.warningSurface,
                  borderRadius: BorderRadius.circular(SigmaCare.radiusPill),
                ),
                child: Text(
                    responded
                        ? _t('تم الرد', 'Answered')
                        : _t('قيد المراجعة', 'Under review'),
                    style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: responded ? SigmaCare.success : SigmaCare.warning)),
              ),
            ]),
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text('${_t('رقم الطلب', 'Request no.')}: \u2066${r['reference'] ?? ''}\u2069',
                  style: const TextStyle(fontSize: 12, color: SigmaCare.muted)),
            ),
            if (responded && answer.isNotEmpty)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                    color: SigmaCare.primaryLight,
                    borderRadius: BorderRadius.circular(SigmaCare.radiusField)),
                child: Text('${_t('رد الإدارة', 'Administration reply')}: $answer',
                    style: const TextStyle(fontSize: 12.5, color: SigmaCare.ink)),
              ),
          ]),
        ),
      ]),
    );
  }

  Widget _intro() => Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [SigmaCare.primary, Color(0xFF2E6BD6)],
          ),
          borderRadius: BorderRadius.circular(SigmaCare.radiusHero),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .16),
                borderRadius: BorderRadius.circular(SigmaCare.radiusControl),
              ),
              child: const Icon(SigmaIcons.creditCard2Front,
                  color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                  _t('اطلب التقسيط المباشر أو اشترِ الآن وادفع لاحقًا',
                      'Ask for direct instalments or buy now and pay later'),
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                      height: 1.4)),
            ),
          ]),
          const SizedBox(height: 10),
          Text(
              _t('أرسل طلبك وتراجع الإدارة الحد الائتماني وتتواصل معك. إرسال الطلب لا يعني الموافقة على التمويل.',
                  'Send your request; the administration reviews your credit limit and contacts you. Sending a request does not mean financing is approved.'),
              style: TextStyle(
                  fontSize: 12.5,
                  height: 1.6,
                  color: Colors.white.withValues(alpha: .88))),
          const SizedBox(height: 14),
          FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: SigmaCare.primary,
                  shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(SigmaCare.radiusControl))),
              onPressed: _sendingLimit ? null : _checkLimit,
              child: Text(_sendingLimit
                  ? _t('جارٍ إرسال طلبك…', 'Sending your request…')
                  : _t('تحقق من الحد الائتماني الآن', 'Check my credit limit now'))),
        ]),
      );

  Widget _empty(IconData icon, String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 32),
        child: Column(children: [
          Icon(icon, size: 40, color: SigmaCare.muted),
          const SizedBox(height: 12),
          Text(text,
              textAlign: TextAlign.center,
              style: const TextStyle(color: SigmaCare.muted)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: CustomAppBar(
            title: _t('اشترِ الآن وادفع لاحقًا', 'Buy now, pay later')),
        body: Column(children: [
          Material(
            color: Theme.of(context).cardColor,
            child: TabBar(
              labelColor: SigmaCare.primary,
              unselectedLabelColor: SigmaCare.muted,
              indicatorColor: SigmaCare.primary,
              labelStyle: const TextStyle(fontWeight: FontWeight.w700),
              tabs: [
                Tab(text: _t('المنتجات', 'Products')),
                Tab(text: _t('طلباتي', 'My requests')),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _failed
                    ? Center(
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                        Text(_t('تعذر تحميل الصفحة.', 'Could not load the page.')),
                        TextButton(
                            onPressed: _load,
                            child: Text(_t('إعادة المحاولة', 'Retry'))),
                      ]))
                    : TabBarView(children: [
                        RefreshIndicator(
                          onRefresh: _load,
                          child: ListView(children: [
                            _intro(),
                            if (_products.isEmpty)
                              _empty(SigmaIcons.inboxes,
                                  _t('لا توجد منتجات متاحة حاليًا.', 'No products available right now.'))
                            else
                              ..._products.map(_productCard),
                          ]),
                        ),
                        RefreshIndicator(
                          onRefresh: _load,
                          child: ListView(
                              padding: const EdgeInsets.only(top: 16),
                              children: [
                                if (!_loggedIn)
                                  _empty(SigmaIcons.person,
                                      _t('سجّل الدخول لمتابعة طلباتك.', 'Sign in to follow your requests.'))
                                else if (_requests.isEmpty)
                                  _empty(SigmaIcons.clipboard2Pulse,
                                      _t('لا توجد طلبات ائتمان بعد.', 'No credit requests yet.'))
                                else
                                  ..._requests.map(_requestCard),
                              ]),
                        ),
                      ]),
          ),
        ]),
      ),
    );
  }
}
