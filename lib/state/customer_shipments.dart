import 'package:flutter/foundation.dart';

import '../data/shipment_repository.dart';
import '../domain/shipment.dart';

/// Нэвтэрсэн хэрэглэгчийн ачааны жагсаалт.
/// [shipments] null бол ачаалж байна, [hasError] true бол уншиж чадаагүй.
class CustomerShipments extends ChangeNotifier {
  CustomerShipments(this._repository, this._ownerId);

  final ShipmentRepository _repository;
  final int _ownerId;
  bool _disposed = false;

  List<Shipment>? _shipments;
  List<Shipment>? get shipments => _shipments;

  bool _hasError = false;
  bool get hasError => _hasError;

  Shipment? byId(int id) =>
      _shipments?.where((shipment) => shipment.id == id).firstOrNull;

  Future<void> load() async {
    try {
      _shipments = await _repository.listForOwner(_ownerId);
      _hasError = false;
    } catch (_) {
      _hasError = true;
    }
    if (!_disposed) notifyListeners();
  }

  Future<List<StatusChange>> history(int id) => _repository.history(id);

  Future<void> add(String trackCode, String description) async {
    await _repository.add(_ownerId, trackCode, description);
    await load();
  }

  Future<void> edit(int id, String trackCode, String description) async {
    await _repository.edit(_ownerId, id, trackCode, description);
    await load();
  }

  Future<void> delete(int id) async {
    await _repository.delete(_ownerId, id);
    await load();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
