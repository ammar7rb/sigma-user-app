
import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/api_response.dart';
import 'package:flutter_sixvalley_ecommerce/features/product/domain/models/product_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/search_product/domain/models/author_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/search_product/domain/models/suggestion_product_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/search_product/domain/services/search_product_service_interface.dart';
import 'package:flutter_sixvalley_ecommerce/helper/api_checker.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_constants.dart';

class SearchProductController with ChangeNotifier {
  final SearchProductServiceInterface? searchProductServiceInterface;
  SearchProductController({required this.searchProductServiceInterface});

  int _filterIndex = 0;
  List<String> _historyList = [];
  List<AuthorModel>? _authorsList;
  List<AuthorModel>? _publishingHouseList;


  int get filterIndex => _filterIndex;
  List<String> get historyList => _historyList;
  List<AuthorModel>? get authorsList => _authorsList;
  List<AuthorModel>? get publishingHouseList => _publishingHouseList;

  final List<int> _selectedAuthorIds = [];
  List<int> get selectedAuthorIds => _selectedAuthorIds;

  final List<int> _publishingHouseIds = [];
  List<int> get publishingHouseIds => _publishingHouseIds;



  double minPriceForFilter = AppConstants.minFilter;
  double maxPriceForFilter = AppConstants.maxFilter;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  int _productTypeIndex = 0;
  int get productTypeIndex => _productTypeIndex;

  String? _minPrice;
  String? get minPrice => _minPrice;

  String? _maxPrice;
  String? get maxPrice => _maxPrice;

  void setMinMaxPriceForFilter(RangeValues currentRangeValues){
    minPriceForFilter = currentRangeValues.start;
    maxPriceForFilter = currentRangeValues.end;
    notifyListeners();
  }


  bool _isFilterApplied = false;
  bool _isSortingApplied = false;

  bool get isFilterApplied => _isFilterApplied;
  bool get isSortingApplied => _isSortingApplied;


  void setFilterApply({bool? isFiltered, bool? isSorted, bool isUpdate = true}) {
    if(isFiltered != null) {
      _isFilterApplied = isFiltered;
    }

    if(isSorted != null) {
      _isSortingApplied = isSorted;
    }

    if(isFiltered != null && isSorted != null && isFiltered && isSorted) {
      _minPrice = null;
      _maxPrice = null;
    }

    if(isUpdate) {
      notifyListeners();
    }
  }

  String sortText = 'low-high';
  void setFilterIndex(int index) {
    _filterIndex = index;
    if(index == 0){
      sortText = 'default';
    } else if(index == 1){
      sortText = 'latest';
    } else if(index == 2){
      sortText = 'a-z';
    }else if(index == 3){
      sortText = 'z-a';
    }
    else if(index == 4){
      sortText = 'low-high';
    }else if(index ==5){
      sortText = 'high-low';
    }
    notifyListeners();
  }

  double minFilterValue = 0;
  double maxFilterValue = 0;
  void setFilterValue(double min, double max){
  minFilterValue = min;
  maxFilterValue = max;
  }



  bool _isClear = true;
  bool get isClear => _isClear;

  void cleanSearchProduct({bool notify = false}) {
    // searchedProduct = ProductModel(products: []);
    searchedProduct = null;
    minFilterValue = 0;
    maxFilterValue = 0;
    _isClear = true;
    if(notify){
      notifyListeners();
    }
  }






  ProductModel? searchedProduct;
  Future searchProduct({required String query, String? categoryIds, String? brandIds,  String? authorIds, String? publishingIds, String? sort, String? priceMin, String? priceMax, required int offset}) async {
    if(query.isNotEmpty){
      searchController.text = query;
    }

    if(offset == 1) {
      _isLoading = true;
      notifyListeners();
    }

    ApiResponseModel apiResponse = await searchProductServiceInterface!.getSearchProductList(query, categoryIds, brandIds, authorIds, publishingIds, sort, priceMin, priceMax, offset, _productTypeIndex == 0 ? 'all' : _productTypeIndex == 1 ? 'physical' : 'digital');
    if (apiResponse.response != null && apiResponse.response!.statusCode == 200) {
      if(offset == 1) {
        searchedProduct = null;
        if(ProductModel.fromJson(apiResponse.response!.data).products != null) {
          searchedProduct = ProductModel.fromJson(apiResponse.response!.data);

          if(searchedProduct?.minPrice != null){
            minFilterValue = searchedProduct!.minPrice!;
            _minPrice = searchedProduct!.minPrice!.toString();
          }
          if(searchedProduct?.maxPrice != null){
            maxFilterValue = searchedProduct!.maxPrice!;
            _maxPrice = searchedProduct!.maxPrice!.toString();
          }

          if(priceMax != null&& priceMax.isNotEmpty) {
            _maxPrice = priceMax;
            maxFilterValue = double.tryParse(priceMax) ?? 0;
          }

          if(priceMin != null && priceMin.isNotEmpty) {
            _minPrice = priceMin;
            minFilterValue = double.tryParse(priceMin) ?? 0;
          }

        }
        if(offset == 1) {
          _isLoading = false;
          notifyListeners();
        }
      }else{
        if(ProductModel.fromJson(apiResponse.response!.data).products != null){
          searchedProduct?.products?.addAll(ProductModel.fromJson(apiResponse.response!.data).products!) ;
          searchedProduct?.offset = (ProductModel.fromJson(apiResponse.response!.data).offset) ;
          searchedProduct?.totalSize = (ProductModel.fromJson(apiResponse.response!.data).totalSize) ;
        }
      }
    } else {
      _isLoading = false;
      ApiChecker.checkApi(apiResponse);
    }
    notifyListeners();
  }


  TextEditingController searchController = TextEditingController();
  FocusNode searchFocusNode = FocusNode();

  SuggestionModel? suggestionModel;
  List<String> nameList = [];
  List<int> idList = [];
  Future<void> getSuggestionProductName(String name) async {

    ApiResponseModel apiResponse = await searchProductServiceInterface!.getSearchProductName(name);
    if (apiResponse.response != null && apiResponse.response!.statusCode == 200) {
      nameList = [];
      idList = [];
      suggestionModel = SuggestionModel.fromJson(apiResponse.response?.data);
      for(int i=0; i< suggestionModel!.products!.length; i++){
        nameList.add(suggestionModel!.products![i].name!);
        idList.add(suggestionModel!.products![i].id!);
      }
    }
    notifyListeners();
  }

  void initHistoryList() {
    _historyList = [];
    _historyList.addAll(searchProductServiceInterface!.getSavedSearchProductName());
  }


  void saveSearchAddress(String searchAddress) async {
    searchProductServiceInterface!.saveSearchProductName(searchAddress);
    if (!_historyList.contains(searchAddress)) {
      _historyList.add(searchAddress);
    }
    notifyListeners();
  }

  void removeSearchAddress(int? index) async {
    _historyList.removeAt(index!);
    searchProductServiceInterface!.clearSavedSearchProductName();
    for(int i =0; i<_historyList.length; i++ ) {
      searchProductServiceInterface!.saveSearchProductName(_historyList[i]);
    }
    notifyListeners();
  }

  void clearSearchAddress() async {
    searchProductServiceInterface!.clearSavedSearchProductName();
    _historyList = [];
    notifyListeners();
  }

  void setInitialFilerData() {
    _filterIndex = 0;
  }


  Future<void> getAuthorList(String? slug) async {
    ApiResponseModel apiResponse = await searchProductServiceInterface!.getAuthorList(slug);

    if (apiResponse.response?.statusCode == 200) {
      _authorsList = [];

      apiResponse.response!.data.forEach((author) {
        _authorsList!.add(AuthorModel.fromJson(author));
      });
    }
    notifyListeners();
  }

  Future<void> getPublishingHouseList(String? slug) async {
    ApiResponseModel apiResponse = await searchProductServiceInterface!.getPublishingHouse(slug);
    if (apiResponse.response?.statusCode == 200) {
      _publishingHouseList = [];
      apiResponse.response?.data.forEach((house) {
        _publishingHouseList?.add(AuthorModel.fromJson(house));
      });
    }
    notifyListeners();
  }

  void checkedToggleAuthors(int index) {
      _authorsList![index].isChecked = !_authorsList![index].isChecked!;

      if(_authorsList![index].isChecked ?? false) {
        if(!_selectedAuthorIds.contains(_authorsList![index].id)) {
          _selectedAuthorIds.add(_authorsList![index].id!);
        }
      }else {
        _selectedAuthorIds.remove(_authorsList![index].id!);
      }
    notifyListeners();
  }

  void checkedTogglePublishingHouse(int index, {bool fromHomePage = false}) {
    if (fromHomePage) {
      _publishingHouseIds.clear();
      for (final house in _publishingHouseList ?? <AuthorModel>[]) {
        house.isChecked = false;
      }
    }
      _publishingHouseList![index].isChecked = !_publishingHouseList![index].isChecked!;
      if(_publishingHouseList![index].isChecked ?? false) {
        if(!_publishingHouseIds.contains(_publishingHouseList![index].id)) {
          _publishingHouseIds.add(_publishingHouseList![index].id!);
        }
      }else {
        _publishingHouseIds.remove(_publishingHouseList![index].id!);
      }
    notifyListeners();
  }

  void setProductTypeIndex(int index, bool notify) {
    _productTypeIndex = index;
    if(notify) {
      notifyListeners();
    }
  }

  Future<void> resetChecked() async {
    await Future.wait([getAuthorList(null), getPublishingHouseList(null)]);
  }

}
