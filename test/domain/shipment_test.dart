import 'package:cargo_app/domain/shipment.dart';
import 'package:cargo_app/domain/shipment_status.dart';
import 'package:cargo_app/ui/format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('нийт төлбөрт олгосон ба жинлээгүй ачаа орохгүй', () {
    Shipment make(ShipmentStatus status, int? price) => Shipment(
      id: 1,
      trackCode: 'TRACK001',
      description: 'Гутал',
      status: status,
      price: price,
    );
    expect(
      outstandingTotal([
        make(ShipmentStatus.registered, null),
        make(ShipmentStatus.arrivedUb, 8000),
        make(ShipmentStatus.delivered, 5000),
      ]),
      8000,
    );
  });

  test('үнэ, жинг уншигдахуйц харуулна', () {
    expect(formatPrice(3200000), '3,200,000₮');
    expect(formatPrice(0), '0₮');
    expect(formatWeight(2500), '2.5 кг');
    expect(formatWeight(1000000), '1000 кг');
  });
}
