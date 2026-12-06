import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_app_bar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/sigma_line_icon.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/sigma_responsive_content.dart';
import 'package:flutter_sixvalley_ecommerce/features/category/controllers/category_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/category/domain/models/category_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/category/widgets/sigma_category_rows.dart';
import 'package:flutter_sixvalley_ecommerce/helper/route_healper.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_care_tokens.dart';
import 'package:provider/provider.dart';

/// Catalog: every main category as one tile. A tile opens that category's
/// products straight away; sub categories are not shown here.
class CategoryScreen extends StatelessWidget {
  final bool fromDashboard;
  const CategoryScreen({super.key, this.fromDashboard = false});

  void _open(CategoryModel category) => RouterHelper.getBrandCategoryRoute(
        action: RouteAction.push,
        isBrand: false,
        id: category.id,
        name: category.name,
        categoryModel: category,
        isAllProduct: true,
      );

  @override
  Widget build(BuildContext context) {
    final arabic = Directionality.of(context) == TextDirection.rtl;
    final title = arabic ? 'التصنيفات' : 'Categories';
    return Scaffold(
      backgroundColor: SigmaCare.page,
      appBar: fromDashboard ? null : CustomAppBar(title: title),
      body: SafeArea(
        child: SigmaResponsiveContent(
          child: Consumer<CategoryController>(
            builder: (context, controller, _) {
              final categories = controller.categoryList;
              return Column(children: [
                if (fromDashboard) _Header(title: title, arabic: arabic),
                Expanded(
                  child: categories.isEmpty
                      ? const Center(child: CircularProgressIndicator())
                      : LayoutBuilder(builder: (context, box) {
                          final columns = box.maxWidth >= 640 ? 3 : 2;
                          return GridView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: columns,
                              mainAxisSpacing: 12,
                              crossAxisSpacing: 12,
                              mainAxisExtent: 150,
                            ),
                            itemCount: categories.length,
                            itemBuilder: (context, index) => _CategoryTile(
                              category: categories[index],
                              arabic: arabic,
                              onTap: () => _open(categories[index]),
                            ),
                          );
                        }),
                ),
              ]);
            },
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String title;
  final bool arabic;
  const _Header({required this.title, required this.arabic});

  @override
  Widget build(BuildContext context) => Container(
        color: SigmaCare.surface,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: SigmaCare.ink)),
              const SizedBox(height: 10),
              Material(
                color: SigmaCare.page,
                borderRadius: BorderRadius.circular(SigmaCare.radiusControl),
                child: InkWell(
                  borderRadius: BorderRadius.circular(SigmaCare.radiusControl),
                  onTap: () =>
                      RouterHelper.getSearchRoute(action: RouteAction.push),
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      borderRadius:
                          BorderRadius.circular(SigmaCare.radiusControl),
                      border: Border.all(color: SigmaCare.border),
                    ),
                    child: Row(children: [
                      const SigmaLineIcon(SigmaLine.search,
                          size: 18, color: SigmaCare.muted),
                      const SizedBox(width: 10),
                      Text(arabic ? 'ابحث عن منتج' : 'Search for a product',
                          style: const TextStyle(
                              fontSize: 13, color: SigmaCare.placeholder)),
                    ]),
                  ),
                ),
              ),
            ]),
      );
}

class _CategoryTile extends StatelessWidget {
  final CategoryModel category;
  final bool arabic;
  final VoidCallback onTap;
  const _CategoryTile(
      {required this.category, required this.arabic, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final count = category.totalProductCount ?? 0;
    return Semantics(
      button: true,
      label: category.name,
      child: Material(
        color: SigmaCare.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SigmaCare.radiusHero),
          side: const BorderSide(color: SigmaCare.subtleBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 14, 10, 12),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              SigmaCategoryCircle(category: category, size: 62),
              const SizedBox(height: 10),
              Text(category.name ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 13,
                      height: 1.35,
                      fontWeight: FontWeight.w700,
                      color: SigmaCare.ink)),
              if (count > 0) ...[
                const SizedBox(height: 2),
                Text(
                    arabic
                        ? '\u2066$count\u2069 منتج'
                        : '\u2066$count\u2069 products',
                    style: const TextStyle(
                        fontSize: 11.5, color: SigmaCare.muted)),
              ],
            ]),
          ),
        ),
      ),
    );
  }
}
