import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../domain/app_exception.dart';
import '../domain/app_user.dart';
import '../domain/pricing.dart';
import '../domain/shipment.dart';
import '../domain/shipment_status.dart';
import 'cloud_errors.dart';

typedef ShipmentRecord = ({Shipment shipment, List<StatusChange> history});

/// Firestore дахь ачаа. Баримтын нэр нь трак код.
/// Дүрмийг энд шалгаж ойлгомжтой мессеж өгнө, Security Rules давхар хамгаална.
class CloudShipments {
  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _shipments =>
      _db.collection('shipments');

  String get _uid {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw const AppException('Гараад, интернэттэй үедээ дахин нэвтэрнэ үү');
    }
    return user.uid;
  }

  /// Админд бүгдийг, хэрэглэгчид зөвхөн өөрийнхийг нь.
  Future<List<ShipmentRecord>> fetch(AppUser user) => guardCloud(() async {
    final query = user.isAdmin
        ? _shipments
        : _shipments.where('ownerUid', isEqualTo: _uid);
    final result = await query.get(const GetOptions(source: Source.server));
    return [for (final doc in result.docs) _toRecord(doc.id, doc.data())];
  });

  Future<void> add(AppUser owner, String trackCode, String description) =>
      _transaction((tx) async {
        await _requireFree(tx, trackCode);
        tx.set(_shipments.doc(trackCode), {
          'ownerUid': _uid,
          'ownerName': owner.name,
          'ownerPhone': owner.phone,
          'description': description,
          'status': ShipmentStatus.registered.name,
          'weightGrams': null,
          'price': null,
          'history': {
            ShipmentStatus.registered.name: FieldValue.serverTimestamp(),
          },
        });
      });

  /// Трак код өөрчлөгдвөл баримтын нэр солигдох тул шинээр үүсгэж, хуучныг устгана.
  Future<void> edit(String oldCode, String newCode, String description) =>
      _transaction((tx) async {
        final data = await _read(tx, oldCode);
        _requireEditable(data);
        if (newCode == oldCode) {
          tx.update(_shipments.doc(oldCode), {'description': description});
          return;
        }
        await _requireFree(tx, newCode);
        tx.set(_shipments.doc(newCode), {...data, 'description': description});
        tx.delete(_shipments.doc(oldCode));
      });

  Future<void> delete(String trackCode) => _transaction((tx) async {
    _requireEditable(await _read(tx, trackCode));
    tx.delete(_shipments.doc(trackCode));
  });

  Future<void> setWeight(String trackCode, int weightGrams) => _transaction((
    tx,
  ) async {
    if (!_statusOf(await _read(tx, trackCode)).canSetWeight) {
      throw const AppException('Жинг зөвхөн «Агуулахад ирсэн» төлөвт бүртгэнэ');
    }
    tx.update(_shipments.doc(trackCode), {
      'weightGrams': weightGrams,
      'price': calculatePrice(weightGrams),
    });
  });

  /// Төлөв ба түүхийг нэг transaction-д бичнэ.
  Future<void> advance(String trackCode, ShipmentStatus to) =>
      _transaction((tx) async {
        final data = await _read(tx, trackCode);
        final error = checkTransition(
          from: _statusOf(data),
          to: to,
          weightGrams: data['weightGrams'] as int?,
        );
        if (error != null) throw AppException(error);
        tx.update(_shipments.doc(trackCode), {
          'status': to.name,
          'history.${to.name}': FieldValue.serverTimestamp(),
        });
      });

  Future<void> _transaction(Future<void> Function(Transaction tx) action) =>
      guardCloud(() => _db.runTransaction(action));

  Future<Map<String, dynamic>> _read(Transaction tx, String trackCode) async {
    final data = (await tx.get(_shipments.doc(trackCode))).data();
    if (data == null) throw const AppException('Ачаа олдсонгүй');
    return data;
  }

  /// Өөр хүний ачааг унших эрхгүй тул permission-denied нь «код эзэнтэй» гэсэн үг.
  Future<void> _requireFree(Transaction tx, String trackCode) async {
    const taken = AppException('Энэ трак код бүртгэлтэй байна');
    try {
      if ((await tx.get(_shipments.doc(trackCode))).exists) throw taken;
    } on FirebaseException catch (e) {
      if (e.code == 'permission-denied') throw taken;
      rethrow;
    }
  }

  void _requireEditable(Map<String, dynamic> data) {
    if (!_statusOf(data).canOwnerEdit) {
      throw const AppException(
        'Зөвхөн «Бүртгүүлсэн» төлөвтэй ачааг засах, устгах боломжтой',
      );
    }
  }

  ShipmentStatus _statusOf(Map<String, dynamic> data) =>
      ShipmentStatus.values.byName(data['status'] as String);

  ShipmentRecord _toRecord(String trackCode, Map<String, dynamic> data) {
    final times = data['history'] as Map<String, dynamic>;
    return (
      shipment: Shipment(
        trackCode: trackCode,
        ownerName: data['ownerName'] as String,
        ownerPhone: data['ownerPhone'] as String,
        description: data['description'] as String,
        status: _statusOf(data),
        weightGrams: data['weightGrams'] as int?,
        price: data['price'] as int?,
      ),
      history: [
        for (final status in ShipmentStatus.values)
          if (times[status.name] case final Timestamp time)
            StatusChange(status, time.toDate()),
      ],
    );
  }
}
