import 'package:cargo_app/data/app_database.dart';
import 'package:cargo_app/data/auth_repository.dart';
import 'package:cargo_app/domain/app_exception.dart';
import 'package:cargo_app/domain/app_user.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Database db;
  late AuthRepository auth;

  setUp(() async {
    db = await openDatabaseAt(
      databaseFactoryFfiNoIsolate,
      inMemoryDatabasePath,
    );
    auth = AuthRepository(db);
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

  test('давхар утсаар бүртгүүлэхгүй', () async {
    await register();
    await expectLater(register(), throwsA(isA<AppException>()));
  });

  test('бэлэн админ нэвтэрнэ, буруу нууц үг алдаа өгнө', () async {
    expect((await auth.login(adminPhone, adminPassword)).isAdmin, isTrue);
    await expectLater(
      auth.login(adminPhone, 'буруу123'),
      throwsA(isA<AppException>()),
    );
  });

  test('нууц үг ил текстээр хадгалагдахгүй', () async {
    await register();
    final rows = await db.query('users');
    expect(rows.toString(), isNot(contains('secret1')));
  });
}
