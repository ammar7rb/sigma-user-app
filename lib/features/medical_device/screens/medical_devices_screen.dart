import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_app_bar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_image_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/sigma_responsive_content.dart';
import 'package:flutter_sixvalley_ecommerce/features/medical_device/domain/medical_device.dart';
import 'package:flutter_sixvalley_ecommerce/features/medical_device/screens/medical_device_details_screen.dart';
import 'package:flutter_sixvalley_ecommerce/helper/price_converter.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_care_tokens.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_icons.dart';

/// The company's medical devices, like the website's «الأجهزة والمستلزمات الطبية» page:
/// a card per device that leads to the technical report request.
class MedicalDevicesScreen extends StatefulWidget {
  final bool fromDashboard;
  const MedicalDevicesScreen({super.key, this.fromDashboard = false});

  @override
  State<MedicalDevicesScreen> createState() => _MedicalDevicesScreenState();
}

class _MedicalDevicesScreenState extends State<MedicalDevicesScreen> {
  final List<MedicalDevice> _devices = [];
  int _page = 0;
  bool _hasMore = true;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load(reset: true);
  }

  Future<void> _load({bool reset = false}) async {
    if (_loading || (!reset && !_hasMore)) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final next = reset ? 1 : _page + 1;
      final result = await MedicalDeviceApi.list(next);
      if (!mounted) return;
      setState(() {
        if (reset) _devices.clear();
        _devices.addAll(result.devices);
        _page = next;
        _hasMore = result.hasMore;
      });
    } catch (_) {
      if (mounted) setState(() => _error = 'تعذر تحميل الأجهزة. حاول تاني.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const title = 'الأجهزة الطبية';
    return Scaffold(
      backgroundColor: SigmaCare.page,
      appBar: widget.fromDashboard ? null : const CustomAppBar(title: title),
      body: SafeArea(
        child: SigmaResponsiveContent(
          child: RefreshIndicator(
            onRefresh: () => _load(reset: true),
            child: NotificationListener<ScrollNotification>(
              onNotification: (n) {
                if (n.metrics.pixels > n.metrics.maxScrollExtent - 300) _load();
                return false;
              },
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  const SliverToBoxAdapter(child: _Intro()),
                  if (_error != null && _devices.isEmpty)
                    SliverToBoxAdapter(
                        child: _Message(
                            text: _error!,
                            action: 'إعادة المحاولة',
                            onAction: () => _load(reset: true)))
                  else if (_devices.isEmpty && _loading)
                    const SliverToBoxAdapter(
                        child: Padding(
                            padding: EdgeInsets.all(40),
                            child: Center(child: CircularProgressIndicator())))
                  else if (_devices.isEmpty)
                    const SliverToBoxAdapter(
                        child: _Message(
                            text: 'مفيش أجهزة معروضة دلوقتي. ارجع تاني قريب.'))
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                      sliver: SliverLayoutBuilder(builder: (context, box) {
                        final columns = box.crossAxisExtent >= 560 ? 3 : 1;
                        return SliverGrid(
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: columns,
                                  mainAxisSpacing: 12,
                                  crossAxisSpacing: 12,
                                  mainAxisExtent: columns == 1 ? 372 : 392),
                          delegate: SliverChildBuilderDelegate(
                              (context, index) =>
                                  MedicalDeviceCard(device: _devices[index]),
                              childCount: _devices.length),
                        );
                      }),
                    ),
                  if (_loading && _devices.isNotEmpty)
                    const SliverToBoxAdapter(
                        child: Padding(
                            padding: EdgeInsets.only(bottom: 24),
                            child: Center(child: CircularProgressIndicator()))),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro();

  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.fromLTRB(16, 16, 16, 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: SigmaCare.primary,
          borderRadius: BorderRadius.circular(SigmaCare.radiusHero),
        ),
        child: Row(children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: .14),
                borderRadius: BorderRadius.circular(SigmaCare.radiusControl)),
            child: const Icon(SigmaIcons.clipboard2Pulse,
                color: Colors.white, size: 24),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('الأجهزة الطبية',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700)),
                  SizedBox(height: 4),
                  Text(
                      'اختار الجهاز واطلب الكشف والتقرير الفني. التقرير بيوصلك في الرسائل، وبعدها تقدر تضيف الجهاز للسلة.',
                      style: TextStyle(
                          color: Colors.white, fontSize: 12, height: 1.6)),
                ]),
          ),
        ]),
      );
}

class _Message extends StatelessWidget {
  final String text;
  final String? action;
  final VoidCallback? onAction;
  const _Message({required this.text, this.action, this.onAction});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
        child: Column(children: [
          const Icon(SigmaIcons.heartPulse, size: 36, color: SigmaCare.muted),
          const SizedBox(height: 12),
          Text(text,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 13, height: 1.6, color: SigmaCare.muted)),
          if (action != null)
            TextButton(onPressed: onAction, child: Text(action!)),
        ]),
      );
}

/// The website's device card: picture with the condition chip, name, origin, short description,
/// the device price and the «طلب تقرير فني» button.
class MedicalDeviceCard extends StatelessWidget {
  final MedicalDevice device;
  const MedicalDeviceCard({super.key, required this.device});

  void _open(BuildContext context) => Navigator.of(context).push(
      MaterialPageRoute(
          builder: (_) => MedicalDeviceDetailsScreen(deviceId: device.id)));

  @override
  Widget build(BuildContext context) => Material(
        color: SigmaCare.surface,
        shape: RoundedRectangleBorder(
            side: const BorderSide(color: SigmaCare.subtleBorder, width: .8),
            borderRadius: BorderRadius.circular(SigmaCare.radiusShelf)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _open(context),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SizedBox(
              height: 170,
              child: Stack(fit: StackFit.expand, children: [
                Container(
                  color: SigmaCare.productSurface,
                  padding: const EdgeInsets.all(12),
                  child: CustomImageWidget(
                      image: device.imageUrl, fit: BoxFit.contain),
                ),
                if (device.condition != null)
                  PositionedDirectional(
                      top: 10,
                      start: 10,
                      child: MedicalDeviceConditionChip(isNew: device.isNew)),
              ]),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(device.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 15,
                              height: 1.45,
                              fontWeight: FontWeight.w700,
                              color: SigmaCare.ink)),
                      if (device.origin != null) ...[
                        const SizedBox(height: 4),
                        Text.rich(
                            TextSpan(text: 'بلد المنشأ: ', children: [
                              TextSpan(
                                  text: device.origin,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: SigmaCare.ink)),
                            ]),
                            style: const TextStyle(
                                fontSize: 12, color: SigmaCare.muted)),
                      ],
                      if ((device.description ?? '').isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(device.description!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 12,
                                height: 1.6,
                                color: SigmaCare.muted)),
                      ],
                      const Spacer(),
                      Row(children: [
                        if (device.price != null)
                          Expanded(
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('سعر الجهاز',
                                      style: TextStyle(
                                          fontSize: 11,
                                          color: SigmaCare.muted)),
                                  Text(
                                      PriceConverter.convertPrice(
                                          context, device.price),
                                      style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w800,
                                          color: SigmaCare.primary,
                                          fontFeatures: [
                                            FontFeature.tabularFigures()
                                          ])),
                                ]),
                          )
                        else
                          const Spacer(),
                        FilledButton(
                          onPressed: () => _open(context),
                          style: FilledButton.styleFrom(
                              minimumSize: const Size(0, 42),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16)),
                          child: const Text('طلب تقرير فني',
                              style: TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w700)),
                        ),
                      ]),
                    ]),
              ),
            ),
          ]),
        ),
      );
}

class MedicalDeviceConditionChip extends StatelessWidget {
  final bool isNew;
  const MedicalDeviceConditionChip({super.key, required this.isNew});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
          color: isNew ? SigmaCare.success : SigmaCare.warning,
          borderRadius: BorderRadius.circular(SigmaCare.radiusPill),
        ),
        child: Text(isNew ? 'جديد' : 'مستعمل',
            style: const TextStyle(
                color: Colors.white,
                fontSize: 11,
                fontWeight: FontWeight.w700)),
      );
}
