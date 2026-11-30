import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/features/order_details/controllers/order_details_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/order_details/domain/models/order_details_model.dart';
import 'package:flutter_sixvalley_ecommerce/features/order_details/widgets/refund_product_bottomsheet.dart';
import 'package:flutter_sixvalley_ecommerce/features/splash/controllers/splash_controller.dart';
import 'package:flutter_sixvalley_ecommerce/features/splash/domain/models/config_model.dart';
import 'package:flutter_sixvalley_ecommerce/helper/route_healper.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/main.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';
import 'package:provider/provider.dart';

class OrderDetailsStatusWidget extends StatelessWidget {
  final bool isNotification;
  const OrderDetailsStatusWidget({super.key, required this.isNotification});

  @override
  Widget build(BuildContext context) {
    return Consumer<OrderDetailsController>(
      builder: (context, orderProvider, _) {
        return  Container(
          color: Theme.of(context).cardColor,
          child: Stack(children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    RichText(
                      text: TextSpan(
                        text: '${getTranslated('order', context)}# ',
                        style: textRegular.copyWith(
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                          fontSize: Dimensions.fontSizeDefault,
                        ),
                        children: [
                          TextSpan(
                            text: orderProvider.orders?.id.toString(),
                            style: textBold.copyWith(
                              color: Theme.of(context).textTheme.bodyLarge?.color,
                              fontSize: Dimensions.fontSizeLarge,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: Dimensions.paddingSizeSmall),

                    RichText(
                      text: TextSpan(
                        text: getTranslated('your_order_is', context),
                        style: titilliumRegular.copyWith(
                          fontSize: Dimensions.fontSizeLarge,
                          color: Theme.of(context).hintColor,
                        ),
                        children: [
                          TextSpan(
                            text: ' ${orderProvider.orders?.customerStatusLabel ?? getTranslated(orderProvider.orders?.orderStatus, context) ?? ''}',
                            style: textBold.copyWith(
                              fontSize: Dimensions.fontSizeLarge,
                              color: orderProvider.orders?.orderStatus == 'delivered'
                                ? Theme.of(context).colorScheme.onTertiaryContainer
                                : orderProvider.orders?.orderStatus == 'pending'
                                  ? Theme.of(context).primaryColor
                                  : orderProvider.orders?.orderStatus == 'confirmed'
                                    ? Theme.of(context).colorScheme.onTertiaryContainer
                                    : orderProvider.orders?.orderStatus == 'processing'
                                      ? Theme.of(context).colorScheme.outline
                                      : ((orderProvider.orders?.orderStatus == 'canceled' || orderProvider.orders?.orderStatus == "failed")
                                        ? Theme.of(context).colorScheme.error
                                        : Theme.of(context).colorScheme.secondary
                              ),
                            ),
                          ),

                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),

            InkWell(
              onTap: () {
                if(isNotification){
                  RouterHelper.getDashboardRoute(action: RouteAction.pushReplacement);
                }else  if(Navigator.of(context).canPop()){
                  Navigator.of(context).pop();
                }else{
                  RouterHelper.getDashboardRoute(action: RouteAction.pushReplacement);
                }
              },
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical : Dimensions.paddingSizeDefault, horizontal: 0),
                child: Icon(CupertinoIcons.back),
              ),
            ),

            if (orderProvider.orders?.orderStatus == 'delivered' &&
                orderProvider.orders?.orderType != 'POS' &&
                !showRefundRequest(
                  context.read<SplashController>().configModel, orderProvider))
              PositionedDirectional(
                end: 0,
                child: IconButton(
                  tooltip: getTranslated('refund_request', context),
                  icon: const Icon(Icons.assignment_return_outlined),
                  onPressed: showBottomSheet,
                ),
              ),
          ]),
        );
      }
    );
  }

  bool showRefundRequest(ConfigModel? configModel, OrderDetailsController orderDetailsController) => orderDetailsController.orderDetails?.first.order?.status == 'delivered'
    && configModel?.refundDayLimit  == 0
    && !refundRequested(orderDetailsController.orderDetails);

  bool refundRequested (List<OrderDetailsModel>? orderDetails) {
    if(orderDetails == null) return false;

    for(OrderDetailsModel order in orderDetails) {
      if(order.refundReq == 1) {
        return true;
      }
    }
    return false;
  }

}

void showBottomSheet() {
  showModalBottomSheet(
    context: Get.context!,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (context) {
      return Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: RefundProductBottomSheetWidget(
          title: '',
          description: '',
          orderID: '',

        ),
      );
    },
  );






}
