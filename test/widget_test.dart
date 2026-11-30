import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_sixvalley_ecommerce/features/order/domain/models/order_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/profile/domain/models/profile_model.dart';
import 'package:flutter_sixvalley_ecommerce/helper/egypt_location_helper.dart';
import 'package:flutter_sixvalley_ecommerce/utill/app_constants.dart';

void main() {
  test('Arabic includes every English translation key', () {
    final english =
        jsonDecode(File('assets/language/en.json').readAsStringSync()) as Map;
    final arabic =
        jsonDecode(File('assets/language/ar.json').readAsStringSync()) as Map;
    expect(
        english.keys.where((key) =>
            !arabic.containsKey(key) || '${arabic[key]}'.trim().isEmpty),
        isEmpty);
    final placeholder = RegExp(r'\{[A-Za-z_]+\}');
    for (final key in english.keys) {
      expect(
        placeholder.allMatches('${arabic[key]}').map((match) => match.group(0)).toList()..sort(),
        placeholder.allMatches('${english[key]}').map((match) => match.group(0)).toList()..sort(),
        reason: 'Translation placeholders differ for $key',
      );
    }
  });

  test('production dashboard uses the live redesigned customer surfaces', () {
    final dashboard =
        File('lib/features/dashboard/screens/dashboard_screen.dart')
            .readAsStringSync();
    final more = File('lib/features/more/screens/more_screen_view.dart')
        .readAsStringSync();
    final mainSource = File('lib/main.dart').readAsStringSync();

    expect(dashboard, contains('const HomePage()'));
    expect(dashboard,
        contains('screen: const CategoryScreen(fromDashboard: true)'));
    expect(dashboard, contains("name: 'CATEGORY'"));
    expect(dashboard, contains('screen: const MoreScreen()'));
    expect(dashboard, contains("name: 'profile'"));
    expect(dashboard, isNot(contains("name: 'orders'")));
    expect(dashboard, isNot(contains('ProfileDashboardPreview')));
    expect(more, contains('ProfileInfoSectionWidget'));
    expect(more, contains('CustomerWalletScreen'));
    expect(more, isNot(contains('PendingPostPurchaseInvoicesScreen')));
    expect(more, contains('RouterHelper.getOrderScreenRoute'));
    expect(mainSource, contains('if (!kIsWeb)'));
  });

  test(
      'customer polish keeps cart, activation, guest profile and onboarding consistent',
      () {
    final cartWidget =
        File('lib/features/cart/widgets/cart_widget.dart').readAsStringSync();
    final profile =
        File('lib/features/more/widgets/profile_info_section_widget.dart')
            .readAsStringSync();
    final support =
        File('lib/features/support/screens/support_conversation_screen.dart')
            .readAsStringSync();
    final images = File('lib/utill/images.dart').readAsStringSync();

    expect(cartWidget, isNot(contains('CustomCheckbox')));
    expect(profile, contains('if (isGuestMode) ...['));
    expect(support, contains("rawSubject == 'customer_account_activation'"));
    expect(support, contains('Icons.add_photo_alternate_outlined'));
    expect(images, contains('onboarding_secure_payment.png'));
    expect(images, contains('onboarding_medical_delivery.png'));
    expect(File('assets/images/onboarding_secure_payment.png').existsSync(),
        isTrue);
    expect(File('assets/images/onboarding_medical_delivery.png').existsSync(),
        isTrue);
  });

  test('checkout exposes only the three approved prepaid choices', () {
    final paymentSheet = File(
            'lib/features/checkout/widgets/payment_method_bottom_sheet_widget.dart')
        .readAsStringSync();
    final preview =
        File('lib/features/dashboard/screens/customer_polish_preview.dart')
            .readAsStringSync();

    expect(paymentSheet, contains('selectPurchaseWallet'));
    expect(paymentSheet, contains("_channelIndex(methods, 'wallet')"));
    expect(paymentSheet, contains("_channelIndex(methods, 'instapay')"));
    expect(paymentSheet,
        contains('method.paymentChannel?.toLowerCase() == channel'));
    expect(paymentSheet, isNot(contains("name.contains('insta')")));
    expect(paymentSheet, isNot(contains("name.contains('wallet')")));
    expect(paymentSheet, isNot(contains('methods.length > 1 ? 1 : 0')));
    expect(preview, contains('رصيد المحفظة'));
    expect(preview, contains('محفظة إلكترونية'));
    expect(preview, contains('إنستا باي'));
    expect(preview,
        isNot(contains('ستختار عنوان وطريقة الشحن في الخطوة التالية')));
  });

  test('fashion theme renders its matching production home', () {
    final dashboard =
        File('lib/features/dashboard/screens/dashboard_screen.dart')
            .readAsStringSync();
    expect(dashboard, contains('FashionThemeHomePage.loadData(false)'));
    expect(dashboard, contains('const FashionThemeHomePage()'));
  });

  test('active customer surfaces do not navigate to seller storefronts', () {
    for (final path in [
      'lib/features/banner/controllers/banner_controller.dart',
      'lib/features/product_details/widgets/favourite_button_widget.dart',
    ]) {
      expect(
          File(path).readAsStringSync(), isNot(contains('getTopSellerRoute')),
          reason: '$path still exposes seller-store navigation');
    }
  });

  test('production purchase journey uses real routed screens, not previews',
      () {
    final routes = File('lib/helper/route_healper.dart').readAsStringSync();
    final mainSource = File('lib/main.dart').readAsStringSync();
    final checkout = File('lib/features/checkout/screens/checkout_screen.dart')
        .readAsStringSync();
    final transfer =
        File('lib/features/offline_payment/screens/offline_payment_screen.dart')
            .readAsStringSync();
    final pubspec = File('pubspec.yaml').readAsStringSync();

    expect(mainSource,
        contains("if (const bool.fromEnvironment('SCREENSHOT_MODE'))"));
    expect(routes, contains('return CartScreen('));
    expect(routes, contains('return CheckoutScreen('));
    expect(routes, contains('return OfflinePaymentScreen('));
    expect(routes, isNot(contains('CustomerOrderInsuranceScreen(')));
    expect(routes, contains('return const CheckoutRegistrationScreen('));
    expect(routes, contains('return AddNewAddressScreen('));
    expect(routes, isNot(contains('CustomerPolishPreview')));
    expect(checkout, isNot(contains('toggleTermsCheck(isUpdate: false)')));
    expect(transfer, contains('senderNameController'));
    expect(transfer, contains('senderIdentifierController'));
    expect(transfer, contains('_pickedImage'));
    expect(pubspec, contains('family: Care'));
  });

  test('every visual preview has an API-backed production counterpart', () {
    const counterparts = <String, List<String>>{
      'lib/features/home/screens/home_design_preview.dart': [
        'lib/features/home/screens/home_screens.dart',
        'ProductController',
      ],
      'lib/features/more/screens/profile_dashboard_preview.dart': [
        'lib/features/more/screens/more_screen_view.dart',
        'ProfileController',
      ],
      'lib/features/checkout/screens/checkout_phase_preview.dart': [
        'lib/features/checkout/screens/checkout_screen.dart',
        'CheckoutController',
      ],
      'lib/features/dashboard/screens/phase_five_preview.dart': [
        'lib/features/cart/screens/cart_screen.dart',
        'CartController',
      ],
      'lib/features/dashboard/screens/phase_six_preview.dart': [
        'lib/features/dashboard/screens/dashboard_screen.dart',
        'HomePage',
      ],
      'lib/features/dashboard/screens/phase_one_preview.dart': [
        'lib/features/dashboard/screens/dashboard_screen.dart',
        'CategoryScreen',
      ],
      'lib/features/dashboard/screens/customer_polish_preview.dart': [
        'lib/features/offline_payment/screens/offline_payment_screen.dart',
        'CheckoutController',
      ],
    };

    for (final entry in counterparts.entries) {
      expect(File(entry.key).existsSync(), isTrue,
          reason: 'Missing visual reference ${entry.key}');
      final productionFile = File(entry.value.first);
      expect(productionFile.existsSync(), isTrue,
          reason: 'Missing production counterpart for ${entry.key}');
      expect(productionFile.readAsStringSync(), contains(entry.value.last),
          reason: '${entry.key} is not connected to its production state');
    }

    final routes = File('lib/helper/route_healper.dart').readAsStringSync();
    final dashboard =
        File('lib/features/dashboard/screens/dashboard_screen.dart')
            .readAsStringSync();
    const forbiddenPreviewTypes = <String>[
      'PhaseOnePreview',
      'HomeDesignPreview',
      'ProfileDashboardPreview',
      'CheckoutPhasePreview',
      'PhaseFivePreview',
      'PhaseSixPreview',
      'CustomerPolishPreview',
    ];
    for (final type in forbiddenPreviewTypes) {
      expect(routes, isNot(contains(type)));
      expect(dashboard, isNot(contains(type)));
    }
  });

  test('delivery address and shipping prices use the live governorate API', () {
    final address =
        File('lib/features/address/screens/add_new_address_screen.dart')
            .readAsStringSync();
    final constants = File('lib/utill/app_constants.dart').readAsStringSync();
    final shipping =
        File('lib/features/shipping/controllers/shipping_controller.dart')
            .readAsStringSync();

    expect(address, contains('_mapAddressPickerEnabled = false'));
    expect(address, contains('addressController.shippingGovernorates'));
    expect(address, contains('latitude: null'));
    expect(address, contains('longitude: null'));
    expect(constants, contains('/api/v1/mapapi/shipping-governorates'));
    expect(shipping, contains('quoteForAddress'));
    expect(shipping, contains('selectQuoteForAddress'));
    expect(address, contains("_selectedShippingOption = 'normal'"));
    expect(address, contains("'shipping_address_details'"));
    expect(address, isNot(contains("getTranslated('usa', context)")));
    expect(address, isNot(contains("getTranslated('zip', context)")));
    expect(shipping, contains('hasSelectedQuoteForAddress'));
  });

  test('profile and cart expose only the requested customer actions', () {
    final profile = File('lib/features/more/screens/more_screen_view.dart')
        .readAsStringSync();
    final profileHeader =
        File('lib/features/more/widgets/profile_info_section_widget.dart')
            .readAsStringSync();
    final cart =
        File('lib/features/cart/screens/cart_screen.dart').readAsStringSync();

    expect(profile, isNot(contains("getTranslated('TRACK_ORDER', context)")));
    expect(profileHeader, contains('LayoutBuilder'));
    expect(profileHeader, contains('compact: compact'));
    expect(cart, contains('_showCartShippingSelector => false'));
  });

  test('mobile environment and Egypt-only location contract are valid', () {
    expect(AppConstants.baseUrl, isNotEmpty);
    expect(
        EgyptLocationHelper.contains(const LatLng(30.0444, 31.2357)), isTrue);
    expect(
        EgyptLocationHelper.contains(const LatLng(25.2048, 55.2708)), isFalse);
  });

  test('profile parses customer activation support state', () {
    final profile = ProfileModel.fromJson({
      'id': 10,
      'wallet_balance': 0,
      'loyalty_point': 0,
      'activation': {
        'customer_reference': 'C10',
        'status': 'activation_ticket_open',
        'is_active': false,
        'ticket_id': 7,
      },
    });

    expect(profile.activation?.customerReference, 'C10');
    expect(profile.activation?.isActive, isFalse);
    expect(profile.activation?.ticketId, 7);
  });

  test('shipping confirmation fields use API snapshots',
      () {
    final order = Orders.fromJson({
      'id': 44,
      'order_amount': 1000,
      'discount_amount': 0,
      'shipping_cost': 50,
      'extra_discount': 0,
      'shipment_reference': 'SHP-44',
      'customer_delivery_confirmation_status': 'pending',
    });

    expect(order.shipmentReference, 'SHP-44');
    expect(order.customerDeliveryConfirmationStatus, 'pending');
    expect(AppConstants.confirmOrderReceiptUri, contains('confirm-receipt'));
  });

  test('preview visual system is integrated into production customer pages',
      () {
    const productionPages = <String>[
      'lib/features/home/screens/home_screens.dart',
      'lib/features/more/screens/more_screen_view.dart',
      'lib/features/cart/screens/cart_screen.dart',
      'lib/features/checkout/screens/checkout_screen.dart',
      'lib/features/category/screens/category_screen.dart',
      'lib/features/offline_payment/screens/offline_payment_screen.dart',
      'lib/features/product_details/screens/product_details_screen.dart',
    ];

    for (final path in productionPages) {
      final source = File(path).readAsStringSync();
      expect(source, contains('SigmaResponsiveContent'), reason: path);
      expect(source, isNot(contains('SCREENSHOT_MODE')), reason: path);
    }
  });

  test('customer deposits require separate channels and reviewed proof uploads',
      () {
    final source =
        File('lib/features/wallet/screens/customer_wallet_screen.dart')
            .readAsStringSync();

    expect(source, contains("item['payment_channel']"));
    expect(source, isNot(contains('methods.length == 1')));
    expect(source, contains("'payment_note': note.text.trim()"));
    expect(source, contains("['jpg', 'jpeg', 'png', 'webp']"));
    expect(source, contains('5 * 1024 * 1024'));
    expect(source, contains("tr('wallet_payment_method_unavailable')"));
  });

  test('checkout keeps the selected address and shipping quote together', () {
    final checkout =
        File('lib/features/checkout/controllers/checkout_controller.dart')
            .readAsStringSync();
    final addressForm =
        File('lib/features/address/screens/add_new_address_screen.dart')
            .readAsStringSync();
    final checkoutScreen =
        File('lib/features/checkout/screens/checkout_screen.dart')
            .readAsStringSync();

    expect(checkout, contains('selectedAddressId'));
    expect(addressForm, contains('_selectedGovernorate'));
    expect(addressForm, contains("_selectedShippingOption = 'sigma'"));
    expect(addressForm, contains('quoteForAddress('));
    expect(addressForm, contains('selectQuoteForAddress('));
    expect(addressForm, isNot(contains('shippingRatesFor(')));
    expect(addressForm, isNot(contains('select_governorate_to_view_price')));
    expect(addressForm, contains('addressId: addressId'));
    expect(checkoutScreen, contains('hasSelectedQuoteForAddress'));
    expect(checkoutScreen, contains('getAddNewAddressRoute('));
    expect(checkoutScreen, isNot(contains('getSavedAddressListRoute(')));
  });

  test('profile header stays below the device status bar', () {
    final source =
        File('lib/features/more/widgets/profile_info_section_widget.dart')
            .readAsStringSync();

    expect(source, contains('SafeArea('));
    expect(source, contains('bottom: false'));
    expect(source, contains('height: compact ? 48 : 52'));
  });
}
