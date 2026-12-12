import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_sixvalley_ecommerce/data/datasource/remote/dio/logging_interceptor.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_constants.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path/path.dart' as path;

class DioClient {
  /// Called when the server answers that the signed-in account is suspended.
  static void Function()? onAccountSuspended;

  final String baseUrl;
  final LoggingInterceptor loggingInterceptor;
  final SharedPreferences sharedPreferences;

  Dio? dio;
  String? token;
  String? countryCode;

  DioClient(this.baseUrl,
      Dio? dioC, {
        required this.loggingInterceptor,
        required this.sharedPreferences,
      }) {
    token = sharedPreferences.getString(AppConstants.userLoginToken);
    countryCode = sharedPreferences.getString(AppConstants.countryCode) ?? AppConstants.languages[0].countryCode;
    dio = dioC ?? Dio();
    dio
      ?..options.baseUrl = baseUrl
      ..options.connectTimeout = const Duration(seconds: 60)
      ..options.receiveTimeout = const Duration(seconds: 60)
      ..httpClientAdapter
      ..options.headers = {
        'Content-Type': 'application/json; charset=UTF-8',
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        AppConstants.langKey : countryCode == 'US'? 'en': countryCode!.toLowerCase(),

      };
    dio!.interceptors.add(loggingInterceptor);
    dio!.interceptors.add(InterceptorsWrapper(onRequest: (request, handler) {
      final uri = request.uri;
      final api = Uri.parse(baseUrl);
      final endpoint = uri.path.replaceFirst(RegExp(r'/$'), '');
      final sameOrigin =
          uri.scheme == api.scheme && uri.host == api.host && uri.port == api.port;
      final merge = endpoint == AppConstants.mergeGuestCart;
      final guestEndpoint = endpoint == '/api/v1/cart' ||
          endpoint.startsWith('/api/v1/cart/') ||
          endpoint == '/api/v1/customer/address' ||
          endpoint.startsWith('/api/v1/customer/address/') ||
          endpoint.startsWith('/api/v1/shipping-method/') ||
          endpoint == '/api/v1/auth/checkout-register' ||
          endpoint == '/api/v1/digital-payment' ||
          endpoint == '/api/v1/customer/order/place' ||
          endpoint == '/api/v1/customer/order/place-by-offline-payment';
      final customerToken =
          sharedPreferences.getString(AppConstants.userLoginToken)?.trim();
      final signedIn =
          customerToken != null && customerToken.isNotEmpty && customerToken != 'null';
      final guestToken = sharedPreferences.getString(AppConstants.guestOrderToken);
      if (sameOrigin && guestEndpoint && (merge || !signedIn) &&
          guestToken != null && guestToken.length == 64) {
        // Native HTTP clients can forward custom headers when following redirects.
        request.followRedirects = false;
        request.headers['X-Guest-Token'] = guestToken;
      }
      handler.next(request);
    }, onError: (error, handler) {
      final body = error.response?.data;
      final currentToken = sharedPreferences.getString(AppConstants.userLoginToken);
      if (currentToken != null &&
          error.requestOptions.headers['Authorization'] == 'Bearer $currentToken' &&
          error.response?.statusCode == 403 &&
          body is Map &&
          body['account_suspended'] == true) {
        onAccountSuspended?.call();
      }
      handler.next(error);
    }));
  }

  void updateHeader(String? token, String? countryCode) {
    token = token ?? this.token;
    countryCode = countryCode == null ? this.countryCode == 'US' ? 'en': this.countryCode!.toLowerCase(): countryCode == 'US' ? 'en' : countryCode.toLowerCase();
    this.token = token;
    this.countryCode = countryCode;
    dio!.options.headers = {
      'Content-Type': 'application/json; charset=UTF-8',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
      AppConstants.langKey: countryCode == 'US'? 'en':countryCode.toLowerCase(),
    };
  }

  Future<Response> get(String uri, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      var response = await dio!.get(
        uri,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onReceiveProgress: onReceiveProgress,
      );
      return response;
    } on SocketException catch (e) {
      throw SocketException(e.toString());
    } on FormatException catch (_) {
      throw const FormatException("Unable to process the data");
    } catch (e) {
      rethrow;
    }
  }



  Future<Response> getDownload(String uri, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onReceiveProgress,
    String? filePath,
  }) async {
    final directory = await getApplicationDocumentsDirectory();
    final filePath = path.join(directory.path, 'order.pdf');
    try {
      var response = await dio!.download(uri, filePath);
      return response;
    } on SocketException catch (e) {
      throw SocketException(e.toString());
    } on FormatException catch (_) {
      throw const FormatException("Unable to process the data");
    } catch (e) {
      rethrow;
    }
  }



  Future<Response> post(String uri, {
    data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      var response = await dio!.post(
        uri,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );
      return response;
    } on FormatException catch (_) {
      throw const FormatException("Unable to process the data");
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> put(String uri, {
    data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
    ProgressCallback? onSendProgress,
    ProgressCallback? onReceiveProgress,
  }) async {
    try {
      var response = await dio!.put(
        uri,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
        onSendProgress: onSendProgress,
        onReceiveProgress: onReceiveProgress,
      );
      return response;
    } on FormatException catch (_) {
      throw const FormatException("Unable to process the data");
    } catch (e) {
      rethrow;
    }
  }

  Future<Response> delete(String uri, {
    data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      var response = await dio!.delete(
        uri,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
      return response;
    } on FormatException catch (_) {
      throw const FormatException("Unable to process the data");
    } catch (e) {
      rethrow;
    }
  }


}


