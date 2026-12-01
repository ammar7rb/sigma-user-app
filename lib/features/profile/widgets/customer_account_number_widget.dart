import 'package:flutter/material.dart';
import 'package:flutter_sixvalley_ecommerce/localization/language_constrants.dart';

class CustomerAccountNumberWidget extends StatelessWidget {
  final String accountNumber;
  final Color? color;
  const CustomerAccountNumberWidget(
      {super.key, required this.accountNumber, this.color});

  @override
  // One line: label then the number. A SelectableText inside a Wrap takes the
  // whole width, which pushed the number onto its own line.
  Widget build(BuildContext context) => SelectableText.rich(
        TextSpan(children: [
          TextSpan(
              text: '${getTranslated('your_account_number_is', context) ?? ''} ',
              style: TextStyle(fontWeight: FontWeight.w600)),
          TextSpan(
              text: '\u2066$accountNumber\u2069',
              style: TextStyle(fontWeight: FontWeight.w700)),
        ]),
        style: TextStyle(color: color),
      );
}
