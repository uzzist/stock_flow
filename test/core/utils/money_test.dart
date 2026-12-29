import 'package:flutter_test/flutter_test.dart';
import 'package:stock_flow/core/utils/money.dart';

void main() {
  test('formats minor units', () {
    expect(Money.format(1999), r'$19.99');
    expect(Money.format(5), r'$0.05');
    expect(Money.format(123456789), r'$1,234,567.89');
  });

  test('parses valid prices exactly and rejects the rest', () {
    expect(Money.tryParse('19'), 1900);
    expect(Money.tryParse(' 19.9 '), 1990);
    expect(Money.tryParse('0.29'), 29);
    for (final bad in ['', '-1', '1.999', '1,50', 'abc', '.5']) {
      expect(Money.tryParse(bad), null, reason: bad);
    }
  });
}
