import 'dart:async';


import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/features/splash/controllers/splash_controller.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/main.dart';
import 'package:provider/provider.dart';

class NetworkInfo {
  final Connectivity connectivity;
  NetworkInfo(this.connectivity);


  Future<bool> get isConnected async {
    List<ConnectivityResult> result = await connectivity.checkConnectivity();
    return result.contains(ConnectivityResult.wifi)  || result.contains(ConnectivityResult.mobile);
  }


  static bool _online = true;
  static Timer? _debounce;

  static bool _hasNetwork(List<ConnectivityResult> result) =>
      result.any((r) => r != ConnectivityResult.none && r != ConnectivityResult.bluetooth);

  /// Shows a banner only while the phone really has no network. Switching
  /// between Wi-Fi, mobile data, VPN or tethering fires many events in a row,
  /// so they are debounced and a restored connection just hides the banner.
  static void checkConnectivity(BuildContext context) {
    Connectivity().onConnectivityChanged.listen((List<ConnectivityResult> result) {
      final splash = Provider.of<SplashController>(Get.context!, listen: false);
      if (splash.firstTimeConnectionCheck) {
        splash.setFirstTimeConnectionCheck(false);
        return;
      }
      _debounce?.cancel();
      _debounce = Timer(const Duration(seconds: 3), () {
        final ctx = Get.context;
        if (ctx == null) return;
        final online = _hasNetwork(result);
        if (online == _online) return;
        _online = online;
        final messenger = ScaffoldMessenger.of(ctx);
        messenger.hideCurrentSnackBar();
        if (online) return;
        messenger.showSnackBar(SnackBar(
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 90),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          backgroundColor: const Color(0xFF1F2A44),
          duration: const Duration(seconds: 6),
          content: Text(
            getTranslated('no_connection', ctx) ?? '',
            textAlign: TextAlign.center,
          ),
        ));
      });
    });
  }
}
