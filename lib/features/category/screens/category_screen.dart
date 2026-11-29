import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_app_bar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/sigma_line_icon.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/sigma_responsive_content.dart';
import 'package:flutter_sixvalley_ecommerce/features/category/controllers/category_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/category/domain/models/category_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/category/widgets/sigma_category_rows.dart';
import 'package:flutter_sixvalley_ecommerce/helper/route_healper.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_care_tokens.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_icons.dart';
import 'package:provider/provider.dart';

/// Categories: the main categories in a rail at the start, and the chosen one's sub categories beside it.
class CategoryScreen extends StatefulWidget {
  final bool fromDashboard;
  const CategoryScreen({super.key, this.fromDashboard = false});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final arabic = Directionality.of(context) == TextDirection.rtl;
    final title = arabic ? 'التصنيفات' : 'Categories';
    return Scaffold(
      backgroundColor: SigmaCare.page,
      appBar: widget.fromDashboard ? null : CustomAppBar(title: title),
      body: SafeArea(
        child: SigmaResponsiveContent(
          child: Consumer<CategoryController>(
            builder: (context, controller, _) {
              final categories = controller.categoryList;
              if (categories.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }
              final selected = _selected.clamp(0, categories.length - 1);
              return Column(children: [
                if (widget.fromDashboard)
                  _Header(title: title, arabic: arabic),
                Expanded(
                  child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Rail(
                          categories: categories,
                          selected: selected,
                          onSelect: (index) =>
                              setState(() => _selected = index),
                        ),
                        Expanded(
                          child: _CategoryDetails(
                              key: ValueKey(categories[selected].id),
                              category: categories[selected],
                              arabic: arabic),
                        ),
                      ]),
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

class _Rail extends StatelessWidget {
  final List<CategoryModel> categories;
  final int selected;
  final ValueChanged<int> onSelect;
  const _Rail(
      {required this.categories,
      required this.selected,
      required this.onSelect});

  @override
  Widget build(BuildContext context) => Container(
        width: 96,
        decoration: const BoxDecoration(
          color: SigmaCare.surface,
          border: BorderDirectional(
              end: BorderSide(color: SigmaCare.subtleBorder)),
        ),
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 6),
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final active = index == selected;
            return Semantics(
              selected: active,
              button: true,
              child: InkWell(
                onTap: () => onSelect(index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                  decoration: BoxDecoration(
                    color: active ? SigmaCare.primaryLight : null,
                    border: BorderDirectional(
                        start: BorderSide(
                            color:
                                active ? SigmaCare.primary : Colors.transparent,
                            width: 3)),
                  ),
                  child: Column(children: [
                    SigmaCategoryCircle(
                        category: categories[index], size: 44, selected: active),
                    const SizedBox(height: 6),
                    Text(categories[index].name ?? '',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 11,
                            height: 1.35,
                            fontWeight:
                                active ? FontWeight.w700 : FontWeight.w500,
                            color: active ? SigmaCare.primary : SigmaCare.ink)),
                  ]),
                ),
              ),
            );
          },
        ),
      );
}

class _CategoryDetails extends StatelessWidget {
  final CategoryModel category;
  final bool arabic;
  const _CategoryDetails(
      {super.key, required this.category, required this.arabic});

  void _openAll() => RouterHelper.getBrandCategoryRoute(
        action: RouteAction.push,
        isBrand: false,
        id: category.id,
        name: category.name,
        categoryModel: category,
        isAllProduct: true,
      );

  @override
  Widget build(BuildContext context) {
    final subCategories = category.subCategories ?? <SubCategory>[];
    return ListView(
      padding: const EdgeInsets.fromLTRB(12, 14, 12, 24),
      children: [
        // The chosen category with a button to all its products.
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: SigmaCare.surface,
            borderRadius: BorderRadius.circular(SigmaCare.radiusCard),
            border: Border.all(color: SigmaCare.subtleBorder, width: .8),
          ),
          child: Row(children: [
            SigmaCategoryCircle(category: category, size: 46),
            const SizedBox(width: 10),
            Expanded(
              child: Text(category.name ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 15,
                      height: 1.4,
                      fontWeight: FontWeight.w700,
                      color: SigmaCare.ink)),
            ),
          ]),
        ),
        const SizedBox(height: 10),
        _LinkTile(
          title: arabic ? 'كل منتجات القسم' : 'All products in this category',
          emphasized: true,
          onTap: _openAll,
        ),
        if (subCategories.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 18, 4, 8),
            child: Text(arabic ? 'الأقسام الفرعية' : 'Sub categories',
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: SigmaCare.muted)),
          ),
          for (final sub in subCategories)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _SubCategoryCard(
                  parent: category, subCategory: sub, arabic: arabic),
            ),
        ] else
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 24, 8, 0),
            child: Text(
                arabic
                    ? 'مفيش أقسام فرعية للقسم ده. اعرض كل منتجاته من فوق.'
                    : 'No sub categories. Open all its products above.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 12.5, height: 1.6, color: SigmaCare.muted)),
          ),
      ],
    );
  }
}

class _SubCategoryCard extends StatelessWidget {
  final CategoryModel parent;
  final SubCategory subCategory;
  final bool arabic;
  const _SubCategoryCard(
      {required this.parent, required this.subCategory, required this.arabic});

  @override
  Widget build(BuildContext context) {
    final nested = subCategory.subSubCategories ?? [];
    final open = nested.isEmpty
        ? () => RouterHelper.getBrandCategoryRoute(
              action: RouteAction.push,
              isBrand: false,
              id: subCategory.id,
              name: parent.name,
              categoryModel: parent,
            )
        : () => RouterHelper.getBrandCategoryRoute(
              action: RouteAction.push,
              isBrand: false,
              id: subCategory.id,
              name: subCategory.name,
              subCategory: subCategory,
              isAllProduct: true,
            );
    return Container(
      decoration: BoxDecoration(
        color: SigmaCare.surface,
        borderRadius: BorderRadius.circular(SigmaCare.radiusCard),
        border: Border.all(color: SigmaCare.subtleBorder, width: .8),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _LinkTile(title: subCategory.name ?? '', onTap: open, plain: true),
        if (nested.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: Wrap(spacing: 6, runSpacing: 6, children: [
              for (final item in nested)
                ActionChip(
                  label: Text(item.name ?? ''),
                  labelStyle: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: SigmaCare.primary),
                  backgroundColor: SigmaCare.primaryLight,
                  side: BorderSide.none,
                  visualDensity: VisualDensity.compact,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(SigmaCare.radiusPill)),
                  onPressed: () => RouterHelper.getBrandCategoryRoute(
                    action: RouteAction.push,
                    isBrand: false,
                    id: item.id,
                    name: subCategory.name,
                    subCategory: subCategory,
                  ),
                ),
            ]),
          ),
      ]),
    );
  }
}

class _LinkTile extends StatelessWidget {
  final String title;
  final VoidCallback onTap;
  final bool emphasized;
  final bool plain;
  const _LinkTile(
      {required this.title,
      required this.onTap,
      this.emphasized = false,
      this.plain = false});

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final color = emphasized ? SigmaCare.primary : SigmaCare.ink;
    return Material(
      color: plain
          ? Colors.transparent
          : (emphasized ? SigmaCare.primaryLight : SigmaCare.surface),
      borderRadius: BorderRadius.circular(SigmaCare.radiusCard),
      child: InkWell(
        borderRadius: BorderRadius.circular(SigmaCare.radiusCard),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(children: [
            Expanded(
              child: Text(title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: color)),
            ),
            Icon(rtl ? SigmaIcons.arrowLeft : SigmaIcons.arrowRight,
                size: 14, color: emphasized ? SigmaCare.primary : SigmaCare.muted),
          ]),
        ),
      ),
    );
  }
}
