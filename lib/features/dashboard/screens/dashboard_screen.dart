import 'package:flutter_sixvalley_ecommerce/features/auth/screens/customer_suspended_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/home/screens/sigma_care_home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_care_tokens.dart';
import 'package:flutter_sixvalley_ecommerce/features/auth/controllers/auth_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/cart/controllers/cart_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/cart/screens/cart_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/category/screens/category_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/dashboard/models/navigation_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/dashboard/widgets/dashboard_menu_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/deal/controllers/flash_deal_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/restock/controllers/restock_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/search_product/controllers/search_product_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/wishlist/controllers/wishlist_controller.dart';
import 'package:flutter_sixvalley_ecommerce/helper/network_info.dart';
import 'package:flutter_sixvalley_ecommerce/features/splash/controllers/splash_controller.dart';
import 'package:flutter_sixvalley_ecommerce/main.dart';
import 'package:flutter_sixvalley_ecommerce/features/dashboard/widgets/app_exit_card_widget.dart';
import 'package:flutter_sixvalley_ecommerce/features/medical_device/screens/medical_devices_screen.dart';
import 'package:flutter_sixvalley_ecommerce/utill/images.dart';
import 'package:flutter_sixvalley_ecommerce/features/home/screens/aster_theme_home_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/home/screens/fashion_theme_home_screen.dart';
import 'package:flutter_sixvalley_ecommerce/features/home/screens/home_screens.dart';
import 'package:flutter_sixvalley_ecommerce/features/more/screens/more_screen_view.dart';
import 'package:flutter_sixvalley_ecommerce/features/profile/controllers/profile_contrroller.dart';
import 'package:provider/provider.dart';

class DashBoardScreen extends StatefulWidget {
  final int? pageIndex;
  const DashBoardScreen({super.key, required this.pageIndex});
  @override
  DashBoardScreenState createState() => DashBoardScreenState();
}

class DashBoardScreenState extends State<DashBoardScreen> {
  int _pageIndex = 0;
  late List<NavigationModel> _screens;
  final GlobalKey<ScaffoldMessengerState> _scaffoldKey = GlobalKey();
  final PageStorageBucket bucket = PageStorageBucket();

  bool singleVendor = false;

  @override
  void initState() {
    super.initState();

    Provider.of<FlashDealController>(context, listen: false)
        .getFlashDealList(true, true);
    Provider.of<SplashController>(context, listen: false)
        .getBusinessPagesList('default');
    Provider.of<SplashController>(context, listen: false)
        .getBusinessPagesList('pages');
    final auth = context.read<AuthController>();
    if (auth.isLoggedIn()) {
      if (!auth.accountSuspended) {
        context.read<CartController>().mergeGuestCart();
        context.read<WishListController>().getWishList('');
        context.read<RestockController>().getRestockProductList(1, getAll: true);
      }
      Provider.of<ProfileController>(context, listen: false)
          .getUserInfo(context);
    }

    final SplashController splashController =
        Provider.of<SplashController>(context, listen: false);
    singleVendor = splashController.configModel?.businessMode == "single";
    Provider.of<SearchProductController>(context, listen: false)
        .getAuthorList(null);
    Provider.of<SearchProductController>(context, listen: false)
        .getPublishingHouseList(null);

    if (widget.pageIndex != null) {
      _pageIndex = widget.pageIndex!;
    }

    if (splashController.configModel?.activeTheme == "default" ||
        splashController.configModel?.activeTheme == "theme_sigma_care") {
      HomePage.loadData(false);
    } else if (splashController.configModel?.activeTheme == "theme_aster") {
      AsterThemeHomeScreen.loadData(false);
    } else {
      FashionThemeHomePage.loadData(false);
    }

    _screens = [
      NavigationModel(
        name: 'home',
        icon: Images.homeImage,
        screen: (splashController.configModel?.activeTheme ==
                "theme_sigma_care")
            ? const SigmaCareHomeScreen()
            : (splashController.configModel?.activeTheme == "default")
                ? const HomePage()
                : (splashController.configModel?.activeTheme == "theme_aster")
                    ? const AsterThemeHomeScreen()
                    : const FashionThemeHomePage(),
      ),
      NavigationModel(
        name: 'CATEGORY',
        icon: Images.category,
        screen: const CategoryScreen(fromDashboard: true),
      ),
      // The middle tab is the company's medical devices; messages live in the profile page.
      NavigationModel(
        name: 'medical_devices',
        icon: Images.category,
        screen: const MedicalDevicesScreen(fromDashboard: true),
      ),
      NavigationModel(
          name: 'cart',
          icon: Images.cartArrowDownImage,
          screen: const CartScreen(showBackButton: false, fromDashboard: true),
          showCartIcon: true),
      NavigationModel(
          name: 'profile', icon: Images.moreImage, screen: const MoreScreen()),
    ];

    NetworkInfo.checkConnectivity(context);
  }

  @override
  void didUpdateWidget(covariant DashBoardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.pageIndex != null && widget.pageIndex != oldWidget.pageIndex) {
      _pageIndex = widget.pageIndex!;
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final blocked = auth.isLoggedIn() && auth.accountSuspended &&
        (_screens[_pageIndex].name == 'cart' || _screens[_pageIndex].name == 'profile');
    return PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) async {
          if (_pageIndex != 0) {
            _setPage(0);
            return;
          } else {
            await Future.delayed(const Duration(milliseconds: 150));
            if (context.mounted) {
              if (_pageIndex == 0) {
                showModalBottomSheet(
                    backgroundColor: Colors.transparent,
                    context: Get.context!,
                    builder: (_) => const AppExitCard());
              }
            }
          }
          return;
        },
        child: Scaffold(
            key: _scaffoldKey,
            body:
                PageStorage(bucket: bucket, child: blocked
                    ? CustomerSuspendedScreen(onBrowse: () => _setPage(0))
                    : _screens[_pageIndex].screen),
            bottomNavigationBar: Container(
                padding: EdgeInsets.fromLTRB(
                    4, 9, 4, 9 + MediaQuery.paddingOf(context).bottom),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: SigmaCare.border)),
                ),
                child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: _getBottomWidget(singleVendor)))));
  }

  void _setPage(int pageIndex) {
    setState(() {
      _pageIndex = pageIndex;
    });
  }

  List<Widget> _getBottomWidget(bool isSingleVendor) {
    List<Widget> list = [];
    for (int index = 0; index < _screens.length; index++) {
      list.add(Expanded(
          child: CustomMenuWidget(
              isSelected: _pageIndex == index,
              name: _screens[index].name,
              icon: _screens[index].icon,
              showCartCount: _screens[index].showCartIcon ?? false,
              onTap: () => _setPage(index))));
    }
    return list;
  }
}
