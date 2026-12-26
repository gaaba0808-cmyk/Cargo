import 'package:cargo_app/domain/shipment_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('жинтэй ачаа зөвхөн дараагийн төлөв рүү шилжинэ', () {
    for (final from in ShipmentStatus.values) {
      for (final to in ShipmentStatus.values) {
        final error = checkTransition(from: from, to: to, weightGrams: 1000);
        expect(error == null, to.index == from.index + 1, reason: '$from->$to');
      }
    }
  });

  test('жингүй ачааг тээвэрлэлтэд гаргахгүй', () {
    String? check(int? grams) => checkTransition(
      from: ShipmentStatus.atWarehouse,
      to: ShipmentStatus.inTransit,
      weightGrams: grams,
    );
    expect(check(null), isNotNull);
    expect(check(1000), isNull);
  });

  test('засах, жин бүртгэх нь зөвхөн тохирох төлөвт', () {
    expect(ShipmentStatus.values.where((s) => s.canOwnerEdit), [
      ShipmentStatus.registered,
    ]);
    expect(ShipmentStatus.values.where((s) => s.canSetWeight), [
      ShipmentStatus.atWarehouse,
    ]);
  });
}
