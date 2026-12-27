import 'package:cargo_app/data/app_database.dart';
import 'package:cargo_app/data/cloud_shipments.dart';
import 'package:cargo_app/data/shipment_repository.dart';
import 'package:cargo_app/domain/app_exception.dart';
import 'package:cargo_app/domain/app_user.dart';
import 'package:cargo_app/domain/shipment.dart';
import 'package:cargo_app/domain/shipment_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Firestore-ийн оронд бэлэн жагсаалт буцаана. null бол интернэтгүй.
class _FakeCloud extends Fake implements CloudShipments {
  List<ShipmentRecord>? records = [];

  @override
  Future<List<ShipmentRecord>> fetch(AppUser user) async => [
    ...records ?? (throw const OfflineException()),
  ];
}

ShipmentRecord record(String track, String phone, List<int> historyDays) => (
  shipment: Shipment(
    trackCode: track,
    ownerName: 'Эзэн $phone',
    ownerPhone: phone,
    description: 'Гутал',
    status: ShipmentStatus.values[historyDays.length - 1],
  ),
  history: [
    for (final (i, day) in historyDays.indexed)
      StatusChange(ShipmentStatus.values[i], DateTime(2026, 12, day)),
  ],
);

void main() {
  const bat = AppUser(
    id: 5,
    name: 'Бат',
    phone: '99112233',
    role: UserRole.customer,
  );
  const admin = AppUser(
    id: 1,
    name: 'Админ',
    phone: adminPhone,
    role: UserRole.admin,
  );
  late Database db;
  late _FakeCloud cloud;
  late ShipmentRepository repo;

  setUp(() async {
    db = await openDatabaseAt(
      databaseFactoryFfiNoIsolate,
      inMemoryDatabasePath,
    );
    cloud = _FakeCloud();
    repo = ShipmentRepository(db, cloud);
  });
  tearDown(() => db.close());

  Future<List<String>> codes(AppUser user) async => [
    for (final s in await repo.list(user)) s.trackCode,
  ];

  test('админ бүгдийг, хэрэглэгч зөвхөн өөрийнхөө ачааг харна', () async {
    cloud.records = [
      record('TRACK002', '88112233', [21]),
      record('TRACK001', '99112233', [20]),
    ];
    await repo.refresh(admin);
    expect(await codes(admin), ['TRACK002', 'TRACK001']);
    expect(await codes(bat), ['TRACK001']);
  });

  test('төлөвийн түүх огноотойгоо хадгалагдана', () async {
    cloud.records = [
      record('TRACK001', '99112233', [20, 21, 23]),
    ];
    await repo.refresh(bat);
    final history = await repo.history('TRACK001');
    expect(history.map((h) => h.status), ShipmentStatus.values.take(3));
    expect(history.last.changedAt, DateTime(2026, 12, 23));
  });

  test('интернэтгүй үед өмнөх хуулбар хэвээр үлдэнэ', () async {
    cloud.records = [
      record('TRACK001', '99112233', [20]),
    ];
    expect(await repo.tryRefresh(bat), isTrue);
    cloud.records = null;
    expect(await repo.tryRefresh(bat), isFalse);
    expect(await codes(bat), ['TRACK001']);
  });

  test('шинэчлэхэд серверээс устсан ачаа, түүх нь арилна', () async {
    cloud.records = [
      record('TRACK001', '99112233', [20]),
    ];
    await repo.refresh(bat);
    cloud.records = [];
    await repo.refresh(bat);
    expect(await codes(bat), isEmpty);
    expect(await db.query('status_history'), isEmpty);
  });

  test('дундуур нь алдаа гарвал transaction буцаж, хуулбар үлдэнэ', () async {
    cloud.records = [
      record('TRACK001', '99112233', [20]),
    ];
    await repo.refresh(bat);
    // Давхар код UNIQUE дүрмийг зөрчинө.
    cloud.records = [
      record('TRACK002', '99112233', [21]),
      record('TRACK002', '99112233', [22]),
    ];
    await expectLater(repo.refresh(bat), throwsA(isA<DatabaseException>()));
    expect(await codes(bat), ['TRACK001']);
  });
}
