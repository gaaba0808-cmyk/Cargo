import 'package:cargo_app/domain/shipment.dart';
import 'package:cargo_app/domain/shipment_status.dart';
import 'package:cargo_app/ui/format.dart';
import 'package:flutter_test/flutter_test.dart';

Shipment make(
  String track,
  String phone,
  ShipmentStatus status, [
  int? price,
]) => Shipment(
  trackCode: track,
  ownerName: 'Бат',
  ownerPhone: phone,
  description: 'Гутал',
  status: status,
  price: price,
);

void main() {
  test('нийт төлбөрт олгосон ба жинлээгүй ачаа орохгүй', () {
    expect(
      outstandingTotal([
        make('ABCD0001', '99112233', ShipmentStatus.registered),
        make('ABCD0002', '99112233', ShipmentStatus.arrivedUb, 8000),
        make('ABCD0003', '99112233', ShipmentStatus.delivered, 5000),
      ]),
      8000,
    );
  });

  test('трак код, утсаар хайж, төлвөөр шүүнэ', () {
    final all = [
      make('ABCD0001', '99112233', ShipmentStatus.registered),
      make('ABCD0002', '88112233', ShipmentStatus.delivered),
    ];
    List<String> find(String query, [ShipmentStatus? status]) => [
      for (final s in filterShipments(all, query: query, status: status))
        s.trackCode,
    ];
    expect(find(''), ['ABCD0001', 'ABCD0002']);
    expect(find('abcd0001'), ['ABCD0001']);
    expect(find('8811'), ['ABCD0002']);
    expect(find('', ShipmentStatus.delivered), ['ABCD0002']);
    expect(find('9911', ShipmentStatus.delivered), isEmpty);
  });

  test('үнэ, жинг уншигдахуйц харуулна', () {
    expect(formatPrice(3200000), '3,200,000₮');
    expect(formatPrice(0), '0₮');
    expect(formatWeight(2500), '2.5 кг');
    expect(formatWeight(1000000), '1000 кг');
  });
}
