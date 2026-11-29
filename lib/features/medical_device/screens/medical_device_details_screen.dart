import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_app_bar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_image_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/show_custom_snakbar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/sigma_responsive_content.dart';
import 'package:flutter_sixvalley_ecommerce/features/cart/controllers/cart_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/medical_device/domain/medical_device.dart';
import 'package:flutter_sixvalley_ecommerce/features/medical_device/screens/medical_devices_screen.dart';
import 'package:flutter_sixvalley_ecommerce/helper/price_converter.dart';
import 'package:flutter_sixvalley_ecommerce/helper/route_healper.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_care_tokens.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_icons.dart';
import 'package:provider/provider.dart';

/// One device, with the same request section as the website's device page: the inspection price,
/// a confirmation that shows the wallet before and after, the four steps, then the cart.
class MedicalDeviceDetailsScreen extends StatefulWidget {
  final int deviceId;
  const MedicalDeviceDetailsScreen({super.key, required this.deviceId});

  @override
  State<MedicalDeviceDetailsScreen> createState() =>
      _MedicalDeviceDetailsScreenState();
}

class _MedicalDeviceDetailsScreenState extends State<MedicalDeviceDetailsScreen> {
  MedicalDevicePage? _page;
  String? _error;
  bool _busy = false;
  int _image = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _error = null);
    try {
      final page = await MedicalDeviceApi.show(widget.deviceId);
      if (mounted) setState(() => _page = page);
    } catch (_) {
      if (mounted) setState(() => _error = 'تعذر تحميل الجهاز. حاول تاني.');
    }
  }

  /// Runs one action, shows the server's answer and reloads the page state.
  Future<void> _run(Future<String> Function() action,
      {VoidCallback? after}) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final message = await action();
      if (!mounted) return;
      if (message.isNotEmpty) {
        showCustomSnackBar(message, context, isError: false);
      }
      await _load();
      after?.call();
    } catch (error) {
      if (mounted) showCustomSnackBar(MedicalDeviceApi.errorText(error), context);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _requestInspection(MedicalDevicePage page) {
    if (!page.signedIn) {
      RouterHelper.getLoginRoute(
          action: RouteAction.push, onLoginSuccess: _load);
      return;
    }
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: SigmaCare.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
              top: Radius.circular(SigmaCare.radiusShelf))),
      builder: (sheet) => _ConfirmSheet(
        fee: page.device.reportPrice,
        balance: page.walletBalance ?? 0,
        onConfirm: () {
          Navigator.pop(sheet);
          _run(() => MedicalDeviceApi.payReport(
              page.device.id, page.device.reportPrice));
        },
        onTopUp: () {
          Navigator.pop(sheet);
          RouterHelper.getWalletRoute(
              action: RouteAction.push, isBackButtonExist: true);
        },
      ),
    );
  }

  void _addToCart(MedicalDevicePage page) => _run(
        () => MedicalDeviceApi.addToCart(page.device.id),
        after: () {
          if (!mounted) return;
          Provider.of<CartController>(context, listen: false)
              .getCartData(context);
          RouterHelper.getCartScreenRoute(
              action: RouteAction.push, showBackButton: true);
        },
      );

  @override
  Widget build(BuildContext context) {
    final page = _page;
    return Scaffold(
      backgroundColor: SigmaCare.page,
      appBar: CustomAppBar(title: page?.device.name ?? 'الأجهزة الطبية'),
      body: SafeArea(
        child: SigmaResponsiveContent(
          child: page == null
              ? Center(
                  child: _error == null
                      ? const CircularProgressIndicator()
                      : TextButton(
                          onPressed: _load,
                          child: Text('$_error إعادة المحاولة')))
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                    children: [
                      _Gallery(
                          device: page.device,
                          index: _image,
                          onChanged: (i) => setState(() => _image = i)),
                      const SizedBox(height: 14),
                      _Summary(device: page.device),
                      const SizedBox(height: 14),
                      _RequestSection(
                        page: page,
                        busy: _busy,
                        onRequestInspection: () => _requestInspection(page),
                        onAddToCart: () => _addToCart(page),
                        onRequestPurchase: () => _run(
                            () => MedicalDeviceApi.requestPurchase(page.device.id)),
                      ),
                      if ((page.device.description ?? '').isNotEmpty)
                        _Block(
                            title: 'الوصف',
                            child: Text(page.device.description!,
                                style: const TextStyle(
                                    fontSize: 13,
                                    height: 1.8,
                                    color: SigmaCare.ink))),
                      if (page.device.specifications.isNotEmpty)
                        _Block(
                          title: 'المواصفات',
                          child: Column(children: [
                            for (final spec in page.device.specifications)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Padding(
                                        padding: EdgeInsets.only(top: 3),
                                        child: Icon(SigmaIcons.check2,
                                            size: 14, color: SigmaCare.primary),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                          child: Text(spec,
                                              style: const TextStyle(
                                                  fontSize: 13,
                                                  height: 1.6,
                                                  color: SigmaCare.ink))),
                                    ]),
                              ),
                          ]),
                        ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

class _Gallery extends StatelessWidget {
  final MedicalDevice device;
  final int index;
  final ValueChanged<int> onChanged;
  const _Gallery(
      {required this.device, required this.index, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final images = device.images.isEmpty ? [device.imageUrl] : device.images;
    final current = index.clamp(0, images.length - 1);
    return Column(children: [
      Container(
        height: 260,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: SigmaCare.surface,
          borderRadius: BorderRadius.circular(SigmaCare.radiusShelf),
          border: Border.all(color: SigmaCare.subtleBorder, width: .8),
        ),
        child: CustomImageWidget(image: images[current], fit: BoxFit.contain),
      ),
      if (images.length > 1) ...[
        const SizedBox(height: 10),
        SizedBox(
          height: 64,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: images.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, i) => InkWell(
              onTap: () => onChanged(i),
              borderRadius: BorderRadius.circular(SigmaCare.radiusControl),
              child: Container(
                width: 64,
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: SigmaCare.surface,
                  borderRadius: BorderRadius.circular(SigmaCare.radiusControl),
                  border: Border.all(
                      color:
                          i == current ? SigmaCare.primary : SigmaCare.border,
                      width: i == current ? 1.6 : 1),
                ),
                child: CustomImageWidget(image: images[i], fit: BoxFit.contain),
              ),
            ),
          ),
        ),
      ],
    ]);
  }
}

class _Summary extends StatelessWidget {
  final MedicalDevice device;
  const _Summary({required this.device});

  @override
  Widget build(BuildContext context) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Wrap(spacing: 8, runSpacing: 6, children: [
          if (device.condition != null)
            MedicalDeviceConditionChip(isNew: device.isNew),
          if (device.origin != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(
                color: SigmaCare.primaryLight,
                borderRadius: BorderRadius.circular(SigmaCare.radiusPill),
              ),
              child: Text('صناعة ${device.origin}',
                  style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: SigmaCare.primary)),
            ),
        ]),
        const SizedBox(height: 8),
        Text(device.name,
            style: const TextStyle(
                fontSize: 20,
                height: 1.45,
                fontWeight: FontWeight.w700,
                color: SigmaCare.ink)),
        if (device.price != null) ...[
          const SizedBox(height: 6),
          Row(children: [
            const Text('سعر الجهاز  ',
                style: TextStyle(fontSize: 12, color: SigmaCare.muted)),
            Text(PriceConverter.convertPrice(context, device.price),
                style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: SigmaCare.primary)),
          ]),
        ],
      ]);
}

/// «طلب الفحص بتاعك» with the steps, or the inspection price and its button.
class _RequestSection extends StatelessWidget {
  final MedicalDevicePage page;
  final bool busy;
  final VoidCallback onRequestInspection;
  final VoidCallback onAddToCart;
  final VoidCallback onRequestPurchase;
  const _RequestSection({
    required this.page,
    required this.busy,
    required this.onRequestInspection,
    required this.onAddToCart,
    required this.onRequestPurchase,
  });

  @override
  Widget build(BuildContext context) {
    final request = page.request;
    final fee = page.device.reportPrice;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SigmaCare.surface,
        borderRadius: BorderRadius.circular(SigmaCare.radiusShelf),
        border: Border.all(color: SigmaCare.border),
      ),
      child: request != null
          ? _progress(context, request)
          : fee > 0
              ? _offer(context, fee)
              : const Text('الكشف والتقرير الفني مش متاحين للطلب حاليًا.',
                  style: TextStyle(fontSize: 13, color: SigmaCare.muted)),
    );
  }

  Widget _offer(BuildContext context, double fee) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
                color: SigmaCare.primaryLight,
                borderRadius: BorderRadius.circular(SigmaCare.radiusControl)),
            child: const Icon(SigmaIcons.clipboard2Pulse,
                color: SigmaCare.primary, size: 22),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('سعر الكشف والتقرير الفني',
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: SigmaCare.ink)),
              SizedBox(height: 4),
              Text(
                  'فريقنا بيفحص الجهاز ويبعتلك تقرير فني مفصل عن حالته في الرسائل.',
                  style: TextStyle(
                      fontSize: 12, height: 1.6, color: SigmaCare.muted)),
            ]),
          ),
        ]),
        const SizedBox(height: 12),
        Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(PriceConverter.convertPrice(context, fee),
              style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: SigmaCare.primary)),
          const SizedBox(width: 8),
          const Padding(
            padding: EdgeInsets.only(bottom: 4),
            child: Text('بيتخصم من رصيد المحفظة',
                style: TextStyle(fontSize: 11, color: SigmaCare.muted)),
          ),
        ]),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: busy ? null : onRequestInspection,
          icon: const Icon(SigmaIcons.clipboard2Pulse, size: 18),
          label: Text(busy ? 'جاري الإرسال' : 'اطلب الكشف والتقرير الفني'),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(46)),
        ),
        if (!page.signedIn) ...[
          const SizedBox(height: 8),
          const Text('سجّل دخولك الأول عشان تطلب الكشف.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: SigmaCare.muted)),
        ],
      ]);

  Widget _progress(BuildContext context, MedicalDeviceRequest request) =>
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Text('طلب الفحص بتاعك',
            style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: SigmaCare.ink)),
        const SizedBox(height: 12),
        for (var i = 0; i < request.steps.length; i++)
          _Step(
            label: request.steps[i],
            number: i + 1,
            done: i + 1 < request.step,
            current: i + 1 == request.step,
            last: i == request.steps.length - 1,
          ),
        const SizedBox(height: 8),
        ..._next(context, request),
        if (request.conversationId != null) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () =>
                RouterHelper.getSupportTicketRoute(action: RouteAction.push),
            icon: const Icon(SigmaIcons.chatDots, size: 16),
            label: const Text('افتح الرسائل'),
            style:
                OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(44)),
          ),
        ],
      ]);

  List<Widget> _next(BuildContext context, MedicalDeviceRequest request) {
    if (request.viaCart && request.step >= 4) {
      switch (page.cartState) {
        case 'available':
          return [
            FilledButton.icon(
              onPressed: busy ? null : onAddToCart,
              icon: const Icon(SigmaIcons.cartPlus, size: 18),
              label: Text(busy ? 'جاري الإضافة' : 'أضف الجهاز لسلة المشتريات'),
              style:
                  FilledButton.styleFrom(minimumSize: const Size.fromHeight(46)),
            ),
            const SizedBox(height: 6),
            const Text('هيتضاف للسلة وتكمّل الدفع عادي زي أي طلب.',
                style: TextStyle(fontSize: 12, color: SigmaCare.muted)),
          ];
        case 'in_cart':
          return [
            const _Note(text: 'الجهاز في سلة المشتريات.', ok: true),
            FilledButton(
              onPressed: () => RouterHelper.getCartScreenRoute(
                  action: RouteAction.push, showBackButton: true),
              style:
                  FilledButton.styleFrom(minimumSize: const Size.fromHeight(46)),
              child: const Text('كمّل الدفع'),
            ),
          ];
        case 'ordered':
          return [
            const _Note(text: 'طلبت الجهاز.', ok: true),
            OutlinedButton(
              onPressed: () => RouterHelper.getOrderScreenRoute(
                  action: RouteAction.push),
              style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(44)),
              child: const Text('تابع طلبك'),
            ),
          ];
        case 'sold_out':
          return const [
            _Note(text: 'الجهاز ده اتباع. تواصل مع فريق الدعم لو محتاج جهاز زيه.')
          ];
      }
      return const [];
    }
    if (request.step == 4) return [_Note(text: page.purchaseMessage)];
    if (request.step == 3) {
      return [
        FilledButton(
          onPressed: busy ? null : onRequestPurchase,
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(46)),
          child: const Text('طلب شراء الجهاز'),
        ),
      ];
    }
    return const [];
  }
}

class _Step extends StatelessWidget {
  final String label;
  final int number;
  final bool done;
  final bool current;
  final bool last;
  const _Step(
      {required this.label,
      required this.number,
      required this.done,
      required this.current,
      required this.last});

  @override
  Widget build(BuildContext context) {
    final active = done || current;
    return IntrinsicHeight(
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Column(children: [
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done
                  ? SigmaCare.success
                  : current
                      ? SigmaCare.primary
                      : SigmaCare.surface,
              border: Border.all(
                  color: active ? Colors.transparent : SigmaCare.border,
                  width: 1.4),
            ),
            child: done
                ? const Icon(SigmaIcons.check2, size: 14, color: Colors.white)
                : Text('$number',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: current ? Colors.white : SigmaCare.muted)),
          ),
          if (!last)
            Expanded(
              child: Container(
                  width: 2,
                  margin: const EdgeInsets.symmetric(vertical: 2),
                  color: done ? SigmaCare.success : SigmaCare.border),
            ),
        ]),
        const SizedBox(width: 10),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(top: 3, bottom: last ? 0 : 14),
            child: Text(label,
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: current ? FontWeight.w700 : FontWeight.w500,
                    color: active ? SigmaCare.ink : SigmaCare.muted)),
          ),
        ),
      ]),
    );
  }
}

class _Note extends StatelessWidget {
  final String text;
  final bool ok;
  const _Note({required this.text, this.ok = false});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(children: [
          if (ok) ...[
            const Icon(SigmaIcons.checkCircleFill,
                size: 16, color: SigmaCare.success),
            const SizedBox(width: 6),
          ],
          Expanded(
              child: Text(text,
                  style: TextStyle(
                      fontSize: 13,
                      height: 1.6,
                      fontWeight: ok ? FontWeight.w700 : FontWeight.w400,
                      color: ok ? SigmaCare.success : SigmaCare.muted))),
        ]),
      );
}

class _Block extends StatelessWidget {
  final String title;
  final Widget child;
  const _Block({required this.title, required this.child});

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 14),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: SigmaCare.surface,
          borderRadius: BorderRadius.circular(SigmaCare.radiusShelf),
          border: Border.all(color: SigmaCare.subtleBorder, width: .8),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: SigmaCare.ink)),
          const SizedBox(height: 10),
          child,
        ]),
      );
}

/// «تأكيد طلب الكشف»: the price, the wallet balance and what is left, like the website dialog.
class _ConfirmSheet extends StatelessWidget {
  final double fee;
  final double balance;
  final VoidCallback onConfirm;
  final VoidCallback onTopUp;
  const _ConfirmSheet(
      {required this.fee,
      required this.balance,
      required this.onConfirm,
      required this.onTopUp});

  @override
  Widget build(BuildContext context) {
    final enough = balance >= fee;
    String money(double v) => PriceConverter.convertPrice(context, v);
    Widget line(String label, String value, {bool total = false}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(children: [
            Expanded(
                child: Text(label,
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: total ? FontWeight.w700 : FontWeight.w500,
                        color: total ? SigmaCare.ink : SigmaCare.muted))),
            Text(value,
                style: TextStyle(
                    fontSize: total ? 16 : 14,
                    fontWeight: FontWeight.w800,
                    color: total ? SigmaCare.primary : SigmaCare.ink)),
          ]),
        );
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('تأكيد طلب الكشف',
                  style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: SigmaCare.ink)),
              const SizedBox(height: 10),
              line('سعر الكشف', money(fee)),
              line('رصيد المحفظة', money(balance)),
              if (enough) ...[
                const Divider(color: SigmaCare.subtleBorder),
                line('رصيدك بعد الخصم', money(balance - fee), total: true),
                const SizedBox(height: 8),
                Text(
                    'هيتم خصم ${money(fee)} من محفظتك، وبعدها يتم مراجعة طلبك ويوصلك التقرير الفني في الرسائل.',
                    style: const TextStyle(
                        fontSize: 12, height: 1.7, color: SigmaCare.muted)),
              ] else ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                      color: SigmaCare.warningSurface,
                      borderRadius:
                          BorderRadius.circular(SigmaCare.radiusControl)),
                  child: Text(
                      'رصيدك مش مكفي. اشحن محفظتك بـ ${money(fee - balance)} على الأقل وارجع اطلب الكشف.',
                      style: const TextStyle(
                          fontSize: 12.5,
                          height: 1.7,
                          color: SigmaCare.warning)),
                ),
              ],
              const SizedBox(height: 16),
              Row(children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(46)),
                    child: const Text('إلغاء'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    onPressed: enough ? onConfirm : onTopUp,
                    style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(46)),
                    child: Text(enough ? 'تأكيد وخصم من المحفظة' : 'اشحن محفظتك'),
                  ),
                ),
              ]),
            ]),
      ),
    );
  }
}
