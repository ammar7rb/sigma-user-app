import 'package:dio/dio.dart';
import 'package:flutter_sixvalley_ecommerce/data/datasource/remote/dio/dio_client.dart';
import 'package:flutter_sixvalley_ecommerce/data/datasource/remote/dio/logging_interceptor.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_constants.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('guest credential stays on the Sigma session endpoints', () async {
    const base = 'https://sigma.example.test';
    const proof =
        'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ012345678901';
    SharedPreferences.setMockInitialValues({
      AppConstants.guestOrderToken: proof,
    });
    final preferences = await SharedPreferences.getInstance();
    final dio = Dio();
    final client = DioClient(base, dio,
        loggingInterceptor: LoggingInterceptor(),
        sharedPreferences: preferences);
    final requests = <RequestOptions>[];
    dio.interceptors.add(InterceptorsWrapper(onRequest: (request, handler) {
      requests.add(request);
      handler.resolve(Response(requestOptions: request, statusCode: 200));
    }));

    await client.get('/api/v1/cart?guest_id=10');
    await client.post('/api/v1/customer/address/add');
    await client.post('/api/v1/auth/checkout-register');
    await client.get('/api/v1/products/latest?guest_id=10');
    await client.get('https://other.example.test/api/v1/cart');
    await preferences.setString(AppConstants.userLoginToken, 'customer');
    await client.get('/api/v1/cart?guest_id=10');
    await client.post(AppConstants.mergeGuestCart);

    expect(requests.map((request) => request.headers['X-Guest-Token']),
        [proof, proof, proof, null, null, null, proof]);
    expect(requests.where((request) => !request.followRedirects).length, 4);

    await preferences.remove(AppConstants.userLoginToken);
    await preferences.setString(AppConstants.guestOrderToken, 'invalid');
    await client.get('/api/v1/cart?guest_id=10');
    expect(requests.last.headers['X-Guest-Token'], isNull);
  });
}
