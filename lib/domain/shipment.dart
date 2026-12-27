import 'shipment_status.dart';

/// Ачаа. Трак код системд давхардахгүй тул түүгээр нь ялгана.
class Shipment {
  const Shipment({
    required this.trackCode,
    required this.ownerName,
    required this.ownerPhone,
    required this.description,
    required this.status,
    this.weightGrams,
    this.price,
  });

  final String trackCode;
  final String ownerName;
  final String ownerPhone;
  final String description;
  final ShipmentStatus status;

  /// Админ жинлэх хүртэл жин, үнэ хоёул null.
  final int? weightGrams;
  final int? price;
}

/// Төлөв хэзээ солигдсон тухай түүхийн нэг мөр.
class StatusChange {
  const StatusChange(this.status, this.changedAt);

  final ShipmentStatus status;
  final DateTime changedAt;
}

/// Олгоогүй ачаануудын нийт төлбөр. Жинлээгүй ачааг 0 гэж тооцно.
int outstandingTotal(Iterable<Shipment> shipments) => shipments
    .where((s) => s.status != ShipmentStatus.delivered)
    .fold(0, (sum, s) => sum + (s.price ?? 0));

/// Трак код эсвэл эзний утсаар хайж, төлвөөр шүүнэ.
/// [status] null бол бүх төлөв.
List<Shipment> filterShipments(
  List<Shipment> all, {
  String query = '',
  ShipmentStatus? status,
}) {
  final text = query.trim().toUpperCase();
  return all
      .where(
        (s) =>
            (status == null || s.status == status) &&
            (s.trackCode.contains(text) || s.ownerPhone.contains(text)),
      )
      .toList();
}
