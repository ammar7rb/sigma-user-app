import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/common/enums/data_source_enum.dart';
import 'package:flutter_sixvalley_ecommerce/features/category/domain/models/category_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/category/domain/services/category_service_interface.dart';
import 'package:flutter_sixvalley_ecommerce/helper/data_sync_helper.dart';
import 'package:flutter_sixvalley_ecommerce/main.dart';
import 'package:flutter_sixvalley_ecommerce/features/brand/controllers/brand_controller.dart';
import 'package:provider/provider.dart';

class CategoryController extends ChangeNotifier {
  final CategoryServiceInterface? categoryServiceInterface;
  CategoryController({required this.categoryServiceInterface});



  final List<CategoryModel> _filteredCategoryList = [];
  final List<CategoryModel> _categoryList = [];
  int? _categorySelectedIndex;

  List<CategoryModel> get categoryList => _categoryList;
  List<CategoryModel> get filteredCategoryList => _filteredCategoryList;

  int? get categorySelectedIndex => _categorySelectedIndex;

  Future<void> getCategoryList(bool reload) async {
    if(_categoryList.isEmpty || reload) {
      await DataSyncHelper.fetchAndSyncData(
        fetchFromLocal: ()=> categoryServiceInterface!.getList(source: DataSourceEnum.local),
        fetchFromClient: ()=> categoryServiceInterface!.getList(source: DataSourceEnum.client),
        onResponse: (data, source) {
          if(data != null) {
            _categoryList.clear();

            data.forEach((category) => _categoryList.add(CategoryModel.fromJson(category)));
            _categorySelectedIndex = 0;

            onUpdateFilteredCategoryList();
            notifyListeners();

          }
        },
      );
    }

  }


  void onUpdateFilteredCategoryList() {
    _filteredCategoryList.clear();
    _filteredCategoryList.addAll(_categoryList);
  }





  final List<int> _selectedCategoryIds = [];
  List<int> get selectedCategoryIds => _selectedCategoryIds;

  void checkedToggleCategory(int index){
    _filteredCategoryList[index].isSelected = !_filteredCategoryList[index].isSelected!;

    if(_filteredCategoryList[index].isSelected ?? false) {
      if(!_selectedCategoryIds.contains(index)) {
        _selectedCategoryIds.add(index);
      }

    }else {
      _selectedCategoryIds.remove(index);
      _onDisableSubCategorySelection(index);
    }
    notifyListeners();
  }

  void _onDisableSubCategorySelection(int index) {
    _filteredCategoryList[index].subCategories?.forEach((subCategory){
      subCategory.isSelected = false;
    });
  }

  void checkedToggleSubCategory(int index, int subCategoryIndex){
    _filteredCategoryList[index].subCategories![subCategoryIndex].isSelected = !_filteredCategoryList[index].subCategories![subCategoryIndex].isSelected!;
    notifyListeners();
  }

  Future<void> resetChecked() async {
    await getCategoryList(true);
    Provider.of<BrandController>(Get.context!, listen: false).getBrandList(offset: 1);
  }

  void onChangeSelectedIndex(int selectedIndex, {bool isUpdate = true}) {
    _categorySelectedIndex = selectedIndex;
    if(isUpdate){
      notifyListeners();
    }
  }

  void uncheckSellerCategoryList() {
    if(_filteredCategoryList.isNotEmpty) {
      _filteredCategoryList.map((category) {category.isSelected = false;}).toList();
    }
  }


}
