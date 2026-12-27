import 'shipment.dart';
import 'shipment_status.dart';

/// Админд харагдах ачаа: эзний нэр, утастай.
class OwnedShipment {
  const OwnedShipment({
    required this.shipment,
    required this.ownerName,
    required this.ownerPhone,
  });

  final Shipment shipment;
  final String ownerName;
  final String ownerPhone;
}

/// Трак код эсвэл эзний утсаар хайж, төлвөөр шүүнэ.
/// [status] null бол бүх төлөв.
List<OwnedShipment> filterShipments(
  List<OwnedShipment> all, {
  String query = '',
  ShipmentStatus? status,
}) {
  final text = query.trim().toUpperCase();
  return all
      .where(
        (item) =>
            (status == null || item.shipment.status == status) &&
            (item.shipment.trackCode.contains(text) ||
                item.ownerPhone.contains(text)),
      )
      .toList();
}
