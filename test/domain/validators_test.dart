import 'package:cargo_app/domain/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('утас 8 оронтой, 6–9-өөр эхэлнэ', () {
    expect(validatePhone('99112233'), isNull);
    expect(validatePhone('60000000'), isNull);
    for (final bad in ['59112233', '9911223', '991122334', '9911223a', '']) {
      expect(validatePhone(bad), isNotNull, reason: bad);
    }
  });

  test('нууц үг хамгийн багадаа 6 тэмдэгт', () {
    expect(validatePassword('123456'), isNull);
    expect(validatePassword('12345'), isNotNull);
  });

  test('трак код 8–20 латин үсэг, тоо; том үсгэнд шилжинэ', () {
    expect(normalizeTrackCode(' ab12cd34 '), 'AB12CD34');
    expect(validateTrackCode('ab12cd34'), isNull);
    expect(validateTrackCode('A' * 20), isNull);
    for (final bad in ['A' * 7, 'A' * 21, 'AB12-CD34', 'АБВГ1234']) {
      expect(validateTrackCode(bad), isNotNull, reason: bad);
    }
  });

  test('жин 0-ээс их, 1000 кг хүртэл', () {
    expect(parseWeightGrams('2.5'), 2500);
    expect(parseWeightGrams('1,234'), 1234);
    expect(parseWeightGrams('0.001'), 1);
    expect(parseWeightGrams('1000'), 1000000);
    for (final bad in ['0', '-1', '1000.001', '1.2345', 'abc', '']) {
      expect(parseWeightGrams(bad), isNull, reason: bad);
      expect(validateWeight(bad), isNotNull, reason: bad);
    }
  });
}
