import 'package:flutter_sixvalley_ecommerce/helper/price_converter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('prices read like the website: number, space, symbol in one LTR run', () {
    expect(PriceConverter.withSymbol('1,500.00', 'ج.م', true), '\u20661,500.00\u00A0ج.م\u2069');
    expect(PriceConverter.withSymbol('9.99', r'$', false), '\u2066\$\u00A09.99\u2069');
    expect(PriceConverter.withSymbol('5.00', null, true), '\u20665.00\u2069');
  });
}
