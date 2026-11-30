import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_sixvalley_ecommerce/data/local/cache_response.dart';
import 'package:flutter_sixvalley_ecommerce/data/model/api_response.dart';
import 'package:flutter_sixvalley_ecommerce/features/order/domain/models/order_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/order/domain/services/order_service_interface.dart';
import 'package:flutter_sixvalley_ecommerce/helper/api_checker.dart';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/main.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_constants.dart';



class OrderController with ChangeNotifier {
  final OrderServiceInterface orderServiceInterface;
  OrderController({required this.orderServiceInterface});

  bool _isLoading = false;
  bool get isLoading => _isLoading;


  OrderModel? orderModel;
  OrderModel? deliveredOrderModel;
  int _listGeneration = 0;
  Future<void> getOrderList(int offset, String status, {String? type, bool refresh = false}) async {

    final generation = offset == 1 && type != 'reorder' ? ++_listGeneration : _listGeneration;
    final useCache = type == 'reorder' && !kIsWeb;
    final localData = useCache ? await database.getCacheResponseById(AppConstants.orderUri) : null;

    if(type == 'reorder') {
      if(localData != null) {
        deliveredOrderModel = OrderModel.fromJson(jsonDecode(localData.response));
        notifyListeners();
      }
    }

    if(offset == 1) {
      orderModel = null;
      if(refresh) {
        notifyListeners();
      }
    }

    ApiResponseModel apiResponse = await orderServiceInterface.getOrderList(offset, status, type: type);
    if (type != 'reorder' && generation != _listGeneration) return;
    if (apiResponse.response != null && apiResponse.response!.statusCode == 200) {
      if(offset == 1){
        orderModel = OrderModel.fromJson(apiResponse.response?.data);
        if(type == 'reorder'){
          deliveredOrderModel = OrderModel.fromJson(apiResponse.response?.data);

          if (!useCache) {
            notifyListeners();
            return;
          }
          if(localData != null) {
            await database.updateCacheResponse(AppConstants.orderUri, CacheResponseCompanion(
              endPoint: const Value(AppConstants.orderUri),
              header: Value(jsonEncode(apiResponse.response!.headers.map)),
              response: Value(jsonEncode(apiResponse.response!.data)),
            ));
          } else {
            await database.insertCacheResponse(
              CacheResponseCompanion(
                endPoint: const Value(AppConstants.orderUri),
                header: Value(jsonEncode(apiResponse.response!.headers.map)),
                response: Value(jsonEncode(apiResponse.response!.data)),
              ),
            );
          }
        }
      }else {
        orderModel!.orders!.addAll(OrderModel.fromJson(apiResponse.response?.data).orders!);
        orderModel!.offset = OrderModel.fromJson(apiResponse.response?.data).offset;
        orderModel!.totalSize = OrderModel.fromJson(apiResponse.response?.data).totalSize;
      }
    }else{
      ApiChecker.checkApi(apiResponse);
    }
    notifyListeners();
  }

  int _orderTypeIndex = 0;
  int get orderTypeIndex => _orderTypeIndex;

  String selectedType = 'ongoing';
  void setIndex(int index, {bool notify = true}) {
    _orderTypeIndex = index;
    if(notify) {
      notifyListeners();
    }
    if(_orderTypeIndex == 0){
      selectedType = 'ongoing';
      getOrderList(1, 'ongoing');
    }else if(_orderTypeIndex == 1){
      selectedType = 'past';
      getOrderList(1, 'past');
    } else {
      _listGeneration++;
    }
    if(notify) {
      notifyListeners();
    }
  }


  Orders? trackingModel;
  Future<void> initTrackingInfo(String orderID) async {
      ApiResponseModel apiResponse = await orderServiceInterface.getTrackingInfo(orderID);
      if (apiResponse.response != null && apiResponse.response!.statusCode == 200) {
        trackingModel = Orders.fromJson(apiResponse.response!.data);
      }
      notifyListeners();
  }


  Future<ApiResponseModel> cancelOrder(BuildContext context, int? orderId) async {
    _isLoading = true;
    ApiResponseModel apiResponse = await orderServiceInterface.cancelOrder(orderId);
    if (apiResponse.response != null && apiResponse.response!.statusCode == 200) {
      _isLoading = false;

    } else {
      _isLoading = false;
      ApiChecker.checkApi( apiResponse);
    }
    notifyListeners();
    return apiResponse;
  }





  void resetOrderList({bool isUpdate = true}) {
    orderModel = null;
    deliveredOrderModel = null;

    if(isUpdate){
      notifyListeners();
    }
  }

}
