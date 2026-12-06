import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_care_tokens.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_icons.dart';
import 'package:flutter_sixvalley_ecommerce/features/subscription/widgets/credit_limit_strip.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/paginated_list_view_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/category/domain/models/category_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/product/controllers/product_controller.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:flutter_sixvalley_ecommerce/utill/images.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/custom_app_bar_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/no_internet_screen_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/product_shimmer_widget.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/product_widget.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:provider/provider.dart';

class BrandAndCategoryProductScreen extends StatefulWidget {
  final bool isBrand;
  final int? id;
  final String? name;
  final String? image;
  final CategoryModel? categoryModel;
  final SubCategory? subCategory;
  final bool isInsideSubSubCategory;
  final bool isAllProduct;

  const BrandAndCategoryProductScreen({
    super.key,
    required this.isBrand,
    required this.id,
    required this.name,
    this.image,
    this.subCategory,
    this.isInsideSubSubCategory = false,
    this.categoryModel,
    this.isAllProduct = false
  });

  @override
  State<BrandAndCategoryProductScreen> createState() => _BrandAndCategoryProductScreenState();
}

class _BrandAndCategoryProductScreenState extends State<BrandAndCategoryProductScreen> {
  final TextEditingController searchTextEditingController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  void _getProducts(int? id) async {
    await Provider.of<ProductController>(context, listen: false).initBrandOrCategoryProductList(isBrand: widget.isBrand, id: id, offset: 1, isUpdate: false);
  }


  @override
  void initState() {
    final ProductController productController = Provider.of<ProductController>(context, listen: false);

    productController.setCategorySearchProductText('', isUpdate: false);

    if(widget.id != null){
      productController.updateSelectedCategoryId(id: widget.id!, isUpdate: false);
    }
    _getProducts(widget.id);

    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CustomAppBar(title: widget.name),
      body: Consumer<ProductController>(
        builder: (context, productController, child) {
          return Column(children: [
            const CreditLimitStrip(),
            _SearchBar(
              controller: searchTextEditingController,
              hint: getTranslated('search_products', context) ?? '',
              onChanged: productController.setCategorySearchProductText,
              onSearch: () => productController.initBrandOrCategoryProductList(
                isBrand: widget.isBrand,
                id: productController.selectedCategoryId,
                searchProduct: searchTextEditingController.text.trim(),
                offset: 1,
                isUpdate: true,
              ),
              onClear: () {
                searchTextEditingController.clear();
                productController.setCategorySearchProductText('');
                productController.initBrandOrCategoryProductList(
                  isBrand: widget.isBrand,
                  id: productController.selectedCategoryId,
                  offset: 1,
                  isUpdate: true,
                );
              },
            ),
            if ((productController.brandOrCategoryProductList?.totalSize ?? 0) > 0)
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 4),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                      Directionality.of(context) == TextDirection.rtl
                          ? '\u2066${productController.brandOrCategoryProductList!.totalSize}\u2069 منتج'
                          : '\u2066${productController.brandOrCategoryProductList!.totalSize}\u2069 products',
                      style: const TextStyle(fontSize: 12, color: SigmaCare.muted)),
                ),
              ),

            (productController.brandOrCategoryProductList?.products?.isNotEmpty ?? false) ?
            Flexible(child: Padding(
              padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeLarge),
              child: PaginatedListView(
                scrollController: _scrollController,
                onPaginate: (offset) async {
                  await productController.initBrandOrCategoryProductList(isBrand: widget.isBrand, id: widget.id, offset: offset ?? 1, searchProduct: searchTextEditingController.text);
                },
                limit: productController.brandOrCategoryProductList?.limit,
                totalSize: productController.brandOrCategoryProductList?.totalSize,
                offset: productController.brandOrCategoryProductList?.offset,
                itemView :  Expanded(
                  child: MasonryGridView.count(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall).copyWith(top: Dimensions.paddingSizeExtraSmall),
                    crossAxisCount: MediaQuery.of(context).size.width> 480 ? 3 : 2,
                    itemCount: productController.brandOrCategoryProductList?.products?.length ?? 0,
                    itemBuilder: (BuildContext context, int index) {
                      return ProductWidget(productModel: productController.brandOrCategoryProductList!.products![index], productNameLine: 1,);
                    },
                  ),
                ),
              ),
            )) : productController.brandOrCategoryProductList == null ?
            Flexible(child: Padding(
              padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
              child: ProductShimmer(isHomePage: false, isEnabled: productController.brandOrCategoryProductList == null),
            )) :
            const Flexible(child: NoInternetOrDataScreenWidget(isNoInternet: false, icon: Images.noProduct, message: 'no_product_found')),

          ]);
        },
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final VoidCallback onSearch;
  final VoidCallback onClear;
  const _SearchBar({
    required this.controller,
    required this.hint,
    required this.onChanged,
    required this.onSearch,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, _) => TextField(
            controller: controller,
            textInputAction: TextInputAction.search,
            onChanged: onChanged,
            onSubmitted: (_) => onSearch(),
            style: const TextStyle(fontSize: 14, color: SigmaCare.ink),
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: SigmaCare.surface,
              hintText: hint,
              hintStyle: const TextStyle(fontSize: 13, color: SigmaCare.placeholder),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              prefixIcon: const Icon(SigmaIcons.search, size: 17, color: SigmaCare.muted),
              suffixIcon: value.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'x',
                      onPressed: onClear,
                      icon: const Icon(SigmaIcons.xLg, size: 14, color: SigmaCare.muted)),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(SigmaCare.radiusControl),
                  borderSide: const BorderSide(color: SigmaCare.border)),
              enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(SigmaCare.radiusControl),
                  borderSide: const BorderSide(color: SigmaCare.border)),
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(SigmaCare.radiusControl),
                  borderSide: const BorderSide(color: SigmaCare.primary, width: 1.4)),
            ),
          ),
        ),
      );
}
