import 'package:cargo_app/domain/pricing.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('даалгаврын жишээ үнэ (тариф 2500₮)', () {
    expect(calculatePrice(2500, tariff: 2500), 6250);
    expect(calculatePrice(1234, tariff: 2500), 3085);
    expect(calculatePrice(500, tariff: 2500), 3000);
  });

  test('миний тариф 3200₮, үнийг бүхэл төгрөгт дугуйлна', () {
    expect(tariffPerKg, 3200);
    expect(calculatePrice(2500), 8000);
    expect(calculatePrice(1234), 3949); // 3948.8
  });
}
