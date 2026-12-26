import 'shipment_status.dart';

class Shipment {
  const Shipment({
    required this.id,
    required this.trackCode,
    required this.description,
    required this.status,
    this.weightGrams,
    this.price,
  });

  final int id;
  final String trackCode;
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
