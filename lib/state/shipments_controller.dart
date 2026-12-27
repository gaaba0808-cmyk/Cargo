import 'package:flutter/foundation.dart';

import '../data/shipment_repository.dart';
import '../domain/app_user.dart';
import '../domain/shipment.dart';
import '../domain/shipment_status.dart';

/// Нэвтэрсэн хүний харах эрхтэй ачаанууд. Хэрэглэгч, админы дэлгэц
/// хоёул үүнийг ашиглана.
class ShipmentsController extends ChangeNotifier {
  ShipmentsController(this._repository, this._user);

  final ShipmentRepository _repository;
  final AppUser _user;
  bool _disposed = false;

  /// null бол анх удаа ачаалж байна.
  List<Shipment>? _all;
  List<Shipment>? get all => _all;

  bool _hasError = false;
  bool get hasError => _hasError;

  /// true бол SQLite дахь сүүлийн хуулбарыг харуулж байна.
  bool _isOffline = false;
  bool get isOffline => _isOffline;

  String _query = '';
  ShipmentStatus? _status;
  ShipmentStatus? get status => _status;

  /// Админы хайлт, шүүлтэд тохирсон ачаанууд.
  List<Shipment> get visible =>
      filterShipments(_all ?? [], query: _query, status: _status);

  /// Тухайн төлөвт байгаа ачааны тоо. [status] null бол нийт тоо.
  int count(ShipmentStatus? status) =>
      filterShipments(_all ?? [], status: status).length;

  Shipment? find(String trackCode) =>
      _all?.where((s) => s.trackCode == trackCode).firstOrNull;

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
      _isOffline = !await _repository.tryRefresh(_user);
      _all = await _repository.list(_user);
      _hasError = false;
    } catch (_) {
      _hasError = true;
    }
    if (!_disposed) notifyListeners();
  }

  Future<List<StatusChange>> history(String trackCode) =>
      _repository.history(trackCode);

  Future<void> add(String trackCode, String description) async {
    await _repository.add(_user, trackCode, description);
    await load();
  }

  Future<void> edit(String oldCode, String newCode, String description) async {
    await _repository.edit(oldCode, newCode, description);
    await load();
  }

  Future<void> delete(String trackCode) async {
    await _repository.delete(trackCode);
    await load();
  }

  Future<void> setWeight(String trackCode, int weightGrams) async {
    await _repository.setWeight(trackCode, weightGrams);
    await load();
  }

  Future<void> advance(String trackCode, ShipmentStatus to) async {
    await _repository.advance(trackCode, to);
    await load();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
