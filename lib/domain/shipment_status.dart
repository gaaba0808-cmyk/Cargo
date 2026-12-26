/// Ачааны төлөв. Дараалал нь чухал: зөвхөн дараагийн төлөв рүү шилжинэ.
enum ShipmentStatus {
  registered('Бүртгүүлсэн'),
  atWarehouse('Агуулахад ирсэн'),
  inTransit('Тээвэрлэж байна'),
  arrivedUb('УБ-д ирсэн'),
  delivered('Олгосон');

  const ShipmentStatus(this.label);

  final String label;

  /// Дараагийн төлөв. Сүүлийн төлөв бол null.
  ShipmentStatus? get next =>
      index + 1 < values.length ? values[index + 1] : null;

  /// Хэрэглэгч ачаагаа зөвхөн энэ үед засаж, устгаж болно.
  bool get canOwnerEdit => this == registered;

  /// Админ жинг зөвхөн энэ үед бүртгэнэ.
  bool get canSetWeight => this == atWarehouse;
}

/// Төлөв солих боломжгүй бол шалтгааныг, болох бол null буцаана.
String? checkTransition({
  required ShipmentStatus from,
  required ShipmentStatus to,
  required int? weightGrams,
}) {
  if (from.next != to) {
    return 'Төлөвийг зөвхөн нэг алхам урагшлуулна';
  }
  if (to == ShipmentStatus.inTransit && weightGrams == null) {
    return 'Эхлээд жинг бүртгэнэ үү';
  }
  return null;
}
