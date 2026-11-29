import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/features/cart/controllers/cart_controller.dart';
import 'package:flutter_sixvalley_ecommerce/common/basewidget/sigma_line_icon.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_care_tokens.dart';
import 'package:provider/provider.dart';

class CustomMenuWidget extends StatelessWidget {
  final bool isSelected;
  final String name;
  final String icon;
  final bool showCartCount;
  final VoidCallback onTap;

  const CustomMenuWidget({
    super.key,
    required this.isSelected,
    required this.name,
    required this.icon,
    required this.onTap,
    this.showCartCount = false,
  });

  SigmaLine _iconForName() {
    switch (name) {
      case 'home':
        return SigmaLine.home;
      case 'medical_devices':
        return SigmaLine.stethoscope;
      case 'CATEGORY':
        return SigmaLine.category;
      case 'cart':
        return SigmaLine.cart;
      case 'orders':
        return SigmaLine.orderPlaced;
      default:
        return SigmaLine.user;
    }
  }

  /// Same as the website mobile bar: line icon over a 10px label,
  /// muted when idle and primary when current.
  @override
  Widget build(BuildContext context) {
    final color = isSelected ? SigmaCare.primary : SigmaCare.muted;
    return InkWell(
      highlightColor: Colors.transparent,
      hoverColor: Colors.transparent,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(clipBehavior: Clip.none, children: [
                SigmaLineIcon(_iconForName(), size: 22, color: color),
                if (showCartCount)
                  PositionedDirectional(
                    top: -4,
                    end: -8,
                    child: Consumer<CartController>(
                        builder: (context, cart, child) => cart.cartList.isEmpty
                            ? const SizedBox()
                            : Container(
                                constraints: const BoxConstraints(minWidth: 16),
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 4),
                                decoration: BoxDecoration(
                                    color: SigmaCare.primary,
                                    borderRadius: BorderRadius.circular(
                                        SigmaCare.radiusPill)),
                                child: Text('${cart.cartList.length}',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        height: 1.5)),
                              )),
                  ),
              ]),
              const SizedBox(height: 4),
              Text(getTranslated(name, context) ?? name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 10,
                      color: color,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w400)),
            ]),
      ),
    );
  }
}
