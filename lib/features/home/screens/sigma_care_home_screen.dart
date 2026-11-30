import 'package:flutter_sixvalley_ecommerce/common/basewidget/sigma_line_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/controllers/auth_controller.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_care_tokens.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_icons.dart';
import 'package:flutter_sixvalley_ecommerce/features/product/enums/product_type.dart';
import 'package:flutter_sixvalley_ecommerce/utill/images.dart';
import 'package:provider/provider.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/sigma_product_card.dart';
import 'package:flutter_sixvalley_ecommerce/features/subscription/widgets/credit_limit_strip.dart';
import 'package:flutter_sixvalley_ecommerce/features/home/domain/homepage_product_sections.dart';
import 'package:flutter_sixvalley_ecommerce/di_container.dart' as di;
import 'package:flutter_sixvalley_ecommerce/data/datasource/remote/dio/dio_client.dart';
import 'package:flutter_sixvalley_ecommerce/features/banner/widgets/banners_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/category/controllers/category_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/category/widgets/category_shimmer_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/category/widgets/sigma_category_rows.dart';
import 'package:flutter_sixvalley_ecommerce/features/home/screens/home_screens.dart';
import 'package:flutter_sixvalley_ecommerce/features/home/widgets/search_home_page_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/product/domain/models/product_model.dart';
import 'package:flutter_sixvalley_ecommerce/helper/route_healper.dart';

class SigmaCareHomeScreen extends StatefulWidget {
  const SigmaCareHomeScreen({super.key});
  @override
  State<SigmaCareHomeScreen> createState() => _SigmaCareHomeScreenState();
}

class _SigmaCareHomeScreenState extends State<SigmaCareHomeScreen> {
  List<Map<String, dynamic>>? _sections;
  bool _failed = false;
  bool _loading = false;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (_loading) return;
    _loading = true;
    try {
      final response =
          await di.sl<DioClient>().get('/api/v1/banners/homepage-layout');
      final data = await readHomepageProductSections(
          Map<String, dynamic>.from(response.data), () async {
        final latest = await di
            .sl<DioClient>()
            .get('/api/v1/products/latest?guest_id=1&limit=20&offset=1');
        return Map<String, dynamic>.from(latest.data);
      });
      if (mounted) {
        setState(() {
          _sections = data;
          _failed = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    } finally {
      _loading = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final arabic = Directionality.of(context) == TextDirection.rtl;
    // Same titles and descriptions as the website home rows.
    const labels = {
      'latest_products': [
        'أحدث المنتجات',
        'Latest Products',
        'اكتشف أحدث الإضافات إلى متجر سيجما.',
        'Explore the latest additions to SIGMA.'
      ],
      'featured_products': [
        'المنتجات المميزة',
        'Featured Products',
        'المنتجات المميزة في مكان واحد.',
        'Discover our featured products.'
      ],
      'featured_deals': [
        'اشتري ووفر',
        'Shop & Save',
        'تصفح المنتجات المتاحة بأسعار مخفضة.',
        'Explore products with current discounts.'
      ],
      'savings_offers': [
        'عروض التوفير',
        'Savings Offers',
        'كل المنتجات المتاحة في مكان واحد.',
        'All available products in one place.'
      ],
    };
    const viewAll = {
      'latest_products': ProductType.latestProduct,
      'featured_products': ProductType.featuredProduct,
      'featured_deals': ProductType.discountedProduct,
      'savings_offers': ProductType.allProduct,
    };
    return SafeArea(
        child: RefreshIndicator(
            onRefresh: () async {
              await HomePage.loadData(true);
              await _load();
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                    child: Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Image.asset(Images.sigmaPrimaryLogo,
                            height: 34, semanticLabel: 'SIGMA'))),
                InkWell(
                    onTap: () =>
                        RouterHelper.getSearchRoute(action: RouteAction.push),
                    child: const SearchHomePageWidget()),
                BannersWidget(),
                const _CategoriesSection(),
                ListTile(
                  leading: const SigmaLineIcon(SigmaLine.stethoscope),
                  title: Text(arabic ? 'الأجهزة الطبية' : 'Medical devices'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => RouterHelper.getDashboardRoute(
                      page: 'medical_devices', action: RouteAction.push),
                ),
                const CreditLimitStrip(),
                if (_sections == null && !_failed)
                  const Padding(
                      padding: EdgeInsets.all(32),
                      child: Center(child: CircularProgressIndicator())),
                if (_failed)
                  Padding(
                      padding: const EdgeInsets.all(20),
                      child: TextButton(
                          onPressed: _load,
                          child: Text(arabic
                              ? 'تعذر تحميل المنتجات. إعادة المحاولة'
                              : 'Could not load products. Retry'))),
                for (final section in _sections ?? <Map<String, dynamic>>[])
                  if ((section['products'] as List).isNotEmpty)
                    Padding(
                        padding: const EdgeInsets.only(top: 24),
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _RowHeading(
                                title: labels[section['key']]
                                        ?[arabic ? 0 : 1] ??
                                    section['title'] as String,
                                description: labels[section['key']]
                                    ?[arabic ? 2 : 3],
                                viewAllLabel: arabic ? 'عرض الكل' : 'View all',
                                productType: viewAll[section['key']],
                              ),
                              const SizedBox(height: 12),
                              _CareProductRail(
                                  products: (section['products'] as List)
                                      .map((p) => Product.fromJson(p))
                                      .toList()),
                            ])),
                _TrackOrderBand(arabic: arabic),
                const SizedBox(height: 28),
              ],
            )));
  }
}

class _CareProductRail extends StatefulWidget {
  final List<Product> products;
  const _CareProductRail({required this.products});
  @override
  State<_CareProductRail> createState() => _CareProductRailState();
}

class _CareProductRailState extends State<_CareProductRail>
    with SingleTickerProviderStateMixin {
  final _scroll = ScrollController();
  late final AnimationController _clock;
  Duration? _previous;
  bool _paused = false;
  @override
  void initState() {
    super.initState();
    _clock =
        AnimationController(vsync: this, duration: const Duration(hours: 1))
          ..addListener(_tick)
          ..repeat();
  }

  void _tick() {
    final now = _clock.lastElapsedDuration ?? Duration.zero;
    final seconds =
        _previous == null ? 0.0 : (now - _previous!).inMicroseconds / 1000000;
    _previous = now;
    if (_paused ||
        !_scroll.hasClients ||
        widget.products.length < 2 ||
        MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    final cycle = widget.products.length * (sigmaRailCardWidth(context) + 12);
    final next = _scroll.offset + seconds.clamp(0.0, .1) * 22;
    _scroll.jumpTo(next >= cycle * 2
        ? next - cycle
        : next.clamp(0.0, _scroll.position.maxScrollExtent));
  }

  @override
  void dispose() {
    _clock.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MouseRegion(
      onEnter: (_) => _paused = true,
      onExit: (_) => _paused = false,
      child: Listener(
        onPointerDown: (_) => _paused = true,
        onPointerUp: (_) => _paused = false,
        onPointerCancel: (_) => _paused = false,
        child: SizedBox(
            height: sigmaRailHeight(sigmaRailCardWidth(context)),
            child: ListView.separated(
              controller: _scroll,
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: widget.products.length < 2
                  ? widget.products.length
                  : widget.products.length * 3,
              separatorBuilder: (context, index) => const SizedBox(width: 12),
              itemBuilder: (_, index) => SizedBox(
                  width: sigmaRailCardWidth(context),
                  child: SigmaProductCard(
                      product:
                          widget.products[index % widget.products.length])),
            )),
      ));
}

/// The website's closing band: «تتبع الطلب» and «تواصل معنا».
class _TrackOrderBand extends StatelessWidget {
  final bool arabic;
  const _TrackOrderBand({required this.arabic});

  @override
  Widget build(BuildContext context) {
    final loggedIn =
        Provider.of<AuthController>(context, listen: false).isLoggedIn();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 28, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(SigmaCare.space20),
        decoration: BoxDecoration(
            color: SigmaCare.primary,
            borderRadius: BorderRadius.circular(SigmaCare.radiusShelf)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(arabic ? 'تتبع الطلب' : 'Track order',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w700)),
          const SizedBox(height: SigmaCare.space4),
          Text(
              arabic
                  ? 'تابع طلبك وتواصل معنا في أي خطوة.'
                  : 'Track your order and contact us whenever you need help.',
              style: const TextStyle(
                  color: Colors.white, fontSize: 13, height: 1.7)),
          const SizedBox(height: SigmaCare.space16),
          Wrap(
              spacing: SigmaCare.space12,
              runSpacing: SigmaCare.space8,
              children: [
                FilledButton(
                  style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: SigmaCare.primary),
                  onPressed: () => loggedIn
                      ? RouterHelper.getOrderScreenRoute(
                          action: RouteAction.push)
                      : RouterHelper.getGuestTrackOrderRoute(
                          action: RouteAction.push),
                  child: Text(arabic ? 'تتبع الطلب' : 'Track order'),
                ),
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white)),
                  onPressed: () => loggedIn
                      ? RouterHelper.getSupportTicketRoute(
                          action: RouteAction.push)
                      : RouterHelper.getContactUsScreenRoute(
                          action: RouteAction.push),
                  child: Text(arabic ? 'تواصل معنا' : 'Contact us'),
                ),
              ]),
        ]),
      ),
    );
  }
}

/// Centered row title, description and «عرض الكل», like `.care-row-title` on the website.
class _RowHeading extends StatelessWidget {
  final String title;
  final String? description;
  final String viewAllLabel;
  final ProductType? productType;
  const _RowHeading(
      {required this.title,
      this.description,
      required this.viewAllLabel,
      this.productType});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(children: [
          Text(title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 21,
                  height: 1.4,
                  fontWeight: FontWeight.w700,
                  color: SigmaCare.ink)),
          if (description != null) ...[
            const SizedBox(height: SigmaCare.space4),
            Text(description!,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 12, color: SigmaCare.muted)),
          ],
          if (productType != null)
            TextButton.icon(
              onPressed: () => RouterHelper.getViewAllProductScreenRoute(
                  productType: productType!, action: RouteAction.push),
              icon: Icon(
                  Directionality.of(context) == TextDirection.rtl
                      ? SigmaIcons.arrowLeft
                      : SigmaIcons.arrowRight,
                  size: 14),
              iconAlignment: IconAlignment.end,
              label: Text(viewAllLabel,
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w600)),
            ),
        ]),
      );
}

class _CategoriesSection extends StatelessWidget {
  const _CategoriesSection();

  @override
  Widget build(BuildContext context) {
    final arabic = Directionality.of(context) == TextDirection.rtl;
    final categories = context.watch<CategoryController>().categoryList;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      padding: const EdgeInsets.only(top: 12, bottom: 10),
      decoration: BoxDecoration(
        color: SigmaCare.surface,
        borderRadius: BorderRadius.circular(SigmaCare.radiusShelf),
        border: Border.all(color: SigmaCare.subtleBorder, width: .8),
      ),
      child: Column(children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 6, 4),
          child: Row(children: [
            Expanded(
                child: Text(arabic ? 'التصنيفات' : 'Categories',
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: SigmaCare.ink))),
            TextButton.icon(
              onPressed: categories.isEmpty
                  ? null
                  : () => RouterHelper.getCategoryScreenRoute(
                      action: RouteAction.push),
              icon: Icon(arabic ? SigmaIcons.arrowLeft : SigmaIcons.arrowRight,
                  size: 13),
              iconAlignment: IconAlignment.end,
              label: Text(arabic ? 'عرض الكل' : 'View all',
                  style: const TextStyle(
                      fontSize: 12, fontWeight: FontWeight.w600)),
            ),
          ]),
        ),
        categories.isEmpty
            ? const CategoryShimmerWidget()
            : SigmaCategoryRows(categories: categories),
      ]),
    );
  }
}
