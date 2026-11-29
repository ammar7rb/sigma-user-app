import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/theme/sigma_care_tokens.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';
import 'package:flutter_sixvalley_ecommerce/utill/custom_themes.dart';
import 'package:flutter_sixvalley_ecommerce/utill/dimensions.dart';

class CustomButton extends StatelessWidget {
  final Function()? onTap;
  final String? buttonText;
  final bool isBuy;
  final bool isBorder;
  final Color? backgroundColor;
  final Color? textColor;
  final Color? borderColor;
  final Color? loadingColor;
  final double? radius;
  final double? fontSize;
  final String? leftIcon;
  final double? borderWidth;
  final bool isLoading;
  final double buttonHeight;

  const CustomButton({
    super.key,
    this.onTap,
    required this.buttonText,
    this.isBuy = false,
    this.isBorder = false,
    this.backgroundColor,
    this.radius,
    this.textColor,
    this.fontSize,
    this.leftIcon,
    this.borderColor,
    this.loadingColor,
    this.borderWidth,
    this.isLoading = false,
    this.buttonHeight = 45,
  });

  @override
  Widget build(BuildContext context) {
    final surface = onTap == null
        ? Theme.of(context).disabledColor
        : backgroundColor ??
            (isBuy ? SigmaCare.primary : Theme.of(context).primaryColor);
    final foreground = textColor ??
        (surface.computeLuminance() > 0.18
            ? SigmaCare.ink
            : Colors.white);
    final progressColor = loadingColor ?? foreground;
    return TextButton(
      onPressed: isLoading ? null : onTap as void Function()?,
      style: TextButton.styleFrom(padding: const EdgeInsets.all(0)),
      child: Container(
        height: buttonHeight,
        alignment: Alignment.center,
        decoration: BoxDecoration(
            border: isBorder
                ? Border.all(
                    color: borderColor ?? Theme.of(context).primaryColor,
                    width: borderWidth ?? 1)
                : null,
            color: surface,
            borderRadius: BorderRadius.circular(radius != null
                ? radius!
                : isBorder
                    ? Dimensions.paddingSizeExtraSmall
                    : Dimensions.paddingSizeSmall)),
        child: isLoading
            ? Center(
                child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    height: 15,
                    width: 15,
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                      strokeWidth: 2,
                    ),
                  ),
                  const SizedBox(width: Dimensions.paddingSizeSmall),
                  Text(getTranslated('loading', context)!,
                      style: textBold.copyWith(color: progressColor)),
                ],
              ))
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (leftIcon != null)
                    Padding(
                      padding: const EdgeInsets.only(right: 5),
                      child: SizedBox(
                          width: 30,
                          child: Padding(
                            padding: const EdgeInsets.all(
                                Dimensions.paddingSizeExtraSmall),
                            child: Image.asset(leftIcon!, color: foreground),
                          )),
                    ),
                  Flexible(
                    child: Text(buttonText ?? "",
                        style: titilliumSemiBold.copyWith(
                          fontSize: fontSize ?? 16,
                          color: foreground,
                        )),
                  ),
                ],
              ),
      ),
    );
  }
}
