import 'package:flutter/foundation.dart';

import '../data/shipment_repository.dart';
import '../domain/owned_shipment.dart';
import '../domain/shipment.dart';
import '../domain/shipment_status.dart';

/// Бүх ачаа, хайлт, шүүлт.
/// [visible] null бол ачаалж байна, [hasError] true бол уншиж чадаагүй.
class AdminShipments extends ChangeNotifier {
  AdminShipments(this._repository);

  final ShipmentRepository _repository;
  bool _disposed = false;

  List<OwnedShipment>? _all;
  String _query = '';

  bool _hasError = false;
  bool get hasError => _hasError;

  ShipmentStatus? _status;
  ShipmentStatus? get status => _status;

  /// Хайлт, шүүлтэд тохирсон ачаанууд.
  List<OwnedShipment>? get visible {
    final all = _all;
    return all == null
        ? null
        : filterShipments(all, query: _query, status: _status);
  }

  /// Тухайн төлөвт байгаа ачааны тоо. [status] null бол нийт тоо.
  int count(ShipmentStatus? status) =>
      filterShipments(_all ?? [], status: status).length;

  OwnedShipment? byId(int id) =>
      _all?.where((item) => item.shipment.id == id).firstOrNull;

  void search(String query) {
    _query = query;
    notifyListeners();
  }

  void selectStatus(ShipmentStatus? status) {
    _status = status;
    notifyListeners();
  }

  Future<void> load() async {
    try {
      _all = await _repository.listAll();
      _hasError = false;
    } catch (_) {
      _hasError = true;
    }
    if (!_disposed) notifyListeners();
  }

  Future<List<StatusChange>> history(int id) => _repository.history(id);

  Future<void> setWeight(int id, int weightGrams) async {
    await _repository.setWeight(id, weightGrams);
    await load();
  }

  Future<void> advance(int id, ShipmentStatus to) async {
    await _repository.advance(id, to);
    await load();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
