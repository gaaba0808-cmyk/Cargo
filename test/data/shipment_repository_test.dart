import 'package:cargo_app/data/app_database.dart';
import 'package:cargo_app/data/auth_repository.dart';
import 'package:cargo_app/data/shipment_repository.dart';
import 'package:cargo_app/domain/app_exception.dart';
import 'package:cargo_app/domain/shipment_status.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Database db;
  late ShipmentRepository repo;
  late int bat;
  late int bold;

  setUp(() async {
    db = await openDatabaseAt(
      databaseFactoryFfiNoIsolate,
      inMemoryDatabasePath,
    );
    repo = ShipmentRepository(db);
    final auth = AuthRepository(db);
    Future<int> register(String phone) async =>
        (await auth.register(name: 'Х', phone: phone, password: '123456')).id;
    bat = await register('99112233');
    bold = await register('88112233');
  });
  tearDown(() => db.close());

  final isAppException = throwsA(isA<AppException>());

  test('ачаа нэмэхэд түүхтэйгээ, том үсгээр хадгалагдана', () async {
    await repo.add(bat, 'track001', 'Гутал');
    final shipment = (await repo.listForOwner(bat)).single;
    expect(shipment.trackCode, 'TRACK001');
    final history = await repo.history(shipment.id);
    expect(history.single.status, ShipmentStatus.registered);
  });

  test('хэрэглэгч зөвхөн өөрийн ачааг харж, засаж, устгана', () async {
    await repo.add(bat, 'TRACK001', 'Гутал');
    final id = (await repo.listForOwner(bat)).single.id;
    expect(await repo.listForOwner(bold), isEmpty);
    await expectLater(repo.edit(bold, id, 'TRACK002', 'Х'), isAppException);
    await expectLater(repo.delete(bold, id), isAppException);
    expect((await repo.listForOwner(bat)).single.trackCode, 'TRACK001');
  });

  test('трак код өөр хэрэглэгчийнхтэй ч давхардахгүй', () async {
    await repo.add(bat, 'TRACK001', 'Гутал');
    await expectLater(repo.add(bold, 'track001', 'Цамц'), isAppException);
  });

  test('«Бүртгүүлсэн»-ээс хойш засах, устгах боломжгүй', () async {
    await repo.add(bat, 'TRACK001', 'Гутал');
    final id = (await repo.listForOwner(bat)).single.id;
    await repo.edit(bat, id, 'TRACK002', 'Цамц');
    await db.update('shipments', {'status': ShipmentStatus.atWarehouse.name});
    await expectLater(repo.edit(bat, id, 'TRACK003', 'Х'), isAppException);
    await expectLater(repo.delete(bat, id), isAppException);
  });

  test('устгахад түүх нь хамт устна', () async {
    await repo.add(bat, 'TRACK001', 'Гутал');
    final id = (await repo.listForOwner(bat)).single.id;
    await repo.delete(bat, id);
    expect(await repo.listForOwner(bat), isEmpty);
    expect(await repo.history(id), isEmpty);
  });
}
