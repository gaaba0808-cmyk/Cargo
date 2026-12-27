import 'package:cargo_app/domain/owned_shipment.dart';
import 'package:cargo_app/domain/shipment.dart';
import 'package:cargo_app/domain/shipment_status.dart';
import 'package:flutter_test/flutter_test.dart';

OwnedShipment make(String track, String phone, ShipmentStatus status) =>
    OwnedShipment(
      shipment: Shipment(
        id: 1,
        trackCode: track,
        description: 'Гутал',
        status: status,
      ),
      ownerName: 'Бат',
      ownerPhone: phone,
    );

void main() {
  final all = [
    make('ABCD0001', '99112233', ShipmentStatus.registered),
    make('ABCD0002', '88112233', ShipmentStatus.delivered),
  ];
  List<String> find(String query, [ShipmentStatus? status]) => [
    for (final s in filterShipments(all, query: query, status: status))
      s.shipment.trackCode,
  ];

  test('трак код, утсаар хайж, төлвөөр шүүнэ', () {
    expect(find(''), ['ABCD0001', 'ABCD0002']);
    expect(find('abcd0001'), ['ABCD0001']);
    expect(find('8811'), ['ABCD0002']);
    expect(find('', ShipmentStatus.delivered), ['ABCD0002']);
    expect(find('9911', ShipmentStatus.delivered), isEmpty);
  });
}
