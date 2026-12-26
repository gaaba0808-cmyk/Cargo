import 'package:sqflite/sqflite.dart';

import '../domain/app_exception.dart';
import '../domain/shipment.dart';
import '../domain/shipment_status.dart';
import '../domain/validators.dart';

class ShipmentRepository {
  ShipmentRepository(this._db);

  final Database _db;

  Future<List<Shipment>> listForOwner(int ownerId) async {
    final rows = await _db.query(
      'shipments',
      where: 'owner_id = ?',
      whereArgs: [ownerId],
      orderBy: 'id DESC',
    );
    return rows.map(_toShipment).toList();
  }

  Future<List<StatusChange>> history(int shipmentId) async {
    final rows = await _db.query(
      'status_history',
      where: 'shipment_id = ?',
      whereArgs: [shipmentId],
      orderBy: 'id',
    );
    return [
      for (final row in rows)
        StatusChange(
          ShipmentStatus.values.byName(row['status']! as String),
          DateTime.fromMillisecondsSinceEpoch(row['changed_at']! as int),
        ),
    ];
  }

  /// Ачаа ба түүхийн эхний мөрийг нэг transaction-д бичнэ:
  /// аль нэг нь амжилтгүй бол хоёул хадгалагдахгүй.
  Future<void> add(int ownerId, String trackCode, String description) =>
      _guardDuplicate(
        () => _db.transaction((txn) async {
          final id = await txn.insert('shipments', {
            'owner_id': ownerId,
            'track_code': normalizeTrackCode(trackCode),
            'description': description.trim(),
            'status': ShipmentStatus.registered.name,
          });
          await txn.insert('status_history', {
            'shipment_id': id,
            'status': ShipmentStatus.registered.name,
            'changed_at': DateTime.now().millisecondsSinceEpoch,
          });
        }),
      );

  Future<void> edit(
    int ownerId,
    int shipmentId,
    String trackCode,
    String description,
  ) => _guardDuplicate(() async {
    final count = await _db.update(
      'shipments',
      {
        'track_code': normalizeTrackCode(trackCode),
        'description': description.trim(),
      },
      where: _editableWhere,
      whereArgs: _editableArgs(ownerId, shipmentId),
    );
    _requireChanged(count);
  });

  Future<void> delete(int ownerId, int shipmentId) async {
    final count = await _db.delete(
      'shipments',
      where: _editableWhere,
      whereArgs: _editableArgs(ownerId, shipmentId),
    );
    _requireChanged(count);
  }

  /// Эзэн нь мөн эсэх, төлөв нь «Бүртгүүлсэн» эсэхийг query өөрөө шалгана.
  static const _editableWhere = 'id = ? AND owner_id = ? AND status = ?';

  List<Object> _editableArgs(int ownerId, int shipmentId) => [
    shipmentId,
    ownerId,
    ShipmentStatus.registered.name,
  ];

  void _requireChanged(int count) {
    if (count == 0) {
      throw const AppException(
        'Зөвхөн «Бүртгүүлсэн» төлөвтэй өөрийн ачааг засах, устгах боломжтой',
      );
    }
  }

  Future<void> _guardDuplicate(Future<void> Function() action) async {
    try {
      await action();
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw const AppException('Энэ трак код бүртгэлтэй байна');
      }
      rethrow;
    }
  }

  Shipment _toShipment(Map<String, Object?> row) => Shipment(
    id: row['id']! as int,
    trackCode: row['track_code']! as String,
    description: row['description']! as String,
    status: ShipmentStatus.values.byName(row['status']! as String),
    weightGrams: row['weight_grams'] as int?,
    price: row['price'] as int?,
  );
}
