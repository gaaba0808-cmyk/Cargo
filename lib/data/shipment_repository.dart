import 'package:sqflite/sqflite.dart';

import '../domain/app_exception.dart';
import '../domain/app_user.dart';
import '../domain/shipment.dart';
import '../domain/shipment_status.dart';
import '../domain/validators.dart';
import 'cloud_shipments.dart';

/// Бичихдээ Firestore руу, уншихдаа SQLite хуулбараас.
/// [refresh] нь Firestore-оос татаж хуулбарыг шинэчилнэ.
class ShipmentRepository {
  ShipmentRepository(this._db, this._cloud);

  final Database _db;
  final CloudShipments _cloud;

  /// Админд бүх ачаа, хэрэглэгчид зөвхөн өөрийнх нь.
  Future<List<Shipment>> list(AppUser user) async {
    final rows = await _db.rawQuery(
      '''
      SELECT s.*, u.name AS owner_name, u.phone AS owner_phone
      FROM shipments s JOIN users u ON u.id = s.owner_id
      WHERE ? OR u.phone = ?
      ORDER BY s.id DESC''',
      [user.isAdmin ? 1 : 0, user.phone],
    );
    return rows.map(_toShipment).toList();
  }

  Future<List<StatusChange>> history(String trackCode) async {
    final rows = await _db.rawQuery(
      '''
      SELECT h.status, h.changed_at
      FROM status_history h JOIN shipments s ON s.id = h.shipment_id
      WHERE s.track_code = ?
      ORDER BY h.id''',
      [trackCode],
    );
    return [
      for (final row in rows)
        StatusChange(
          ShipmentStatus.values.byName(row['status']! as String),
          DateTime.fromMillisecondsSinceEpoch(row['changed_at']! as int),
        ),
    ];
  }

  /// Хуулбарыг бүхэлд нь сольно. Ачаа, түүхийг нэг transaction-д бичдэг тул
  /// дундуур нь алдаа гарвал өмнөх хуулбар хэвээр үлдэнэ.
  Future<void> refresh(AppUser user) async {
    final records = await _cloud.fetch(user);
    records.sort(
      (a, b) => a.history.first.changedAt.compareTo(b.history.first.changedAt),
    );
    await _db.transaction((txn) async {
      await txn.delete('shipments');
      for (final record in records) {
        await _insert(txn, record);
      }
    });
  }

  /// [refresh]-тэй адил, гэхдээ интернэтгүй бол алдаа биш false буцаана.
  Future<bool> tryRefresh(AppUser user) async {
    try {
      await refresh(user);
      return true;
    } on OfflineException {
      return false;
    }
  }

  Future<void> add(AppUser owner, String trackCode, String description) =>
      _cloud.add(owner, normalizeTrackCode(trackCode), description.trim());

  Future<void> edit(String oldCode, String newCode, String description) =>
      _cloud.edit(oldCode, normalizeTrackCode(newCode), description.trim());

  Future<void> delete(String trackCode) => _cloud.delete(trackCode);

  Future<void> setWeight(String trackCode, int weightGrams) =>
      _cloud.setWeight(trackCode, weightGrams);

  Future<void> advance(String trackCode, ShipmentStatus to) =>
      _cloud.advance(trackCode, to);

  Future<void> _insert(Transaction txn, ShipmentRecord record) async {
    final shipment = record.shipment;
    // Админы утсан дээр эзэн нь хараахан байхгүй байж болно.
    await txn.insert('users', {
      'name': shipment.ownerName,
      'phone': shipment.ownerPhone,
      'role': UserRole.customer.name,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
    final owners = await txn.query(
      'users',
      columns: ['id'],
      where: 'phone = ?',
      whereArgs: [shipment.ownerPhone],
    );
    final id = await txn.insert('shipments', {
      'owner_id': owners.single['id'],
      'track_code': shipment.trackCode,
      'description': shipment.description,
      'weight_grams': shipment.weightGrams,
      'price': shipment.price,
      'status': shipment.status.name,
    });
    for (final change in record.history) {
      await txn.insert('status_history', {
        'shipment_id': id,
        'status': change.status.name,
        'changed_at': change.changedAt.millisecondsSinceEpoch,
      });
    }
  }

  Shipment _toShipment(Map<String, Object?> row) => Shipment(
    trackCode: row['track_code']! as String,
    ownerName: row['owner_name']! as String,
    ownerPhone: row['owner_phone']! as String,
    description: row['description']! as String,
    status: ShipmentStatus.values.byName(row['status']! as String),
    weightGrams: row['weight_grams'] as int?,
    price: row['price'] as int?,
  );
}
