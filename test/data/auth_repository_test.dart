import 'package:cargo_app/data/app_database.dart';
import 'package:cargo_app/data/auth_repository.dart';
import 'package:cargo_app/data/cloud_auth.dart';
import 'package:cargo_app/domain/app_exception.dart';
import 'package:cargo_app/domain/app_user.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class _FakeCloud extends Fake implements CloudAuth {
  bool offline = false;

  @override
  Future<Profile> register(String name, String phone, String password) async =>
      offline
      ? throw const OfflineException()
      : (name: name, phone: phone, role: UserRole.customer);

  @override
  Future<Profile> login(String phone, String password) async => offline
      ? throw const OfflineException()
      : throw const AppException('Утас эсвэл нууц үг буруу байна');

  @override
  Future<void> logout() async {}
}

void main() {
  late Database db;
  late _FakeCloud cloud;
  late AuthRepository auth;

  setUp(() async {
    db = await openDatabaseAt(
      databaseFactoryFfiNoIsolate,
      inMemoryDatabasePath,
    );
    cloud = _FakeCloud();
    auth = AuthRepository(db, cloud);
  });
  tearDown(() => db.close());

  Future<AppUser> register() =>
      auth.register(name: 'Бат', phone: '99112233', password: 'secret1');

  test(
    'бүртгүүлсэн хүн «Хэрэглэгч» ролетой, нэвтэрсэн хэвээр үлдэнэ',
    () async {
      final user = await register();
      expect(user.role, UserRole.customer);
      expect((await auth.currentUser())!.id, user.id);
      await auth.logout();
      expect(await auth.currentUser(), isNull);
    },
  );

  test('сервер татгалзвал хуучин hash-аар нэвтрүүлэхгүй', () async {
    await register();
    await auth.logout();
    await expectLater(
      auth.login('99112233', 'secret1'),
      throwsA(isA<AppException>()),
    );
    expect(await auth.currentUser(), isNull);
  });

  test('интернэтгүй үед өмнө нэвтэрсэн хүн, бэлэн админ орно', () async {
    await register();
    cloud.offline = true;
    expect((await auth.login('99112233', 'secret1')).name, 'Бат');
    expect((await auth.login(adminPhone, adminPassword)).isAdmin, isTrue);
    await expectLater(
      auth.login('99112233', 'буруу123'),
      throwsA(isNot(isA<OfflineException>())),
    );
    await expectLater(
      auth.login('88112233', 'secret1'),
      throwsA(isA<OfflineException>()),
    );
  });

  test('нууц үг ил текстээр хадгалагдахгүй', () async {
    await register();
    final rows = await db.query('users');
    expect(rows.toString(), isNot(contains('secret1')));
  });
}
