import 'package:sqflite/sqflite.dart';

import '../domain/app_exception.dart';
import '../domain/app_user.dart';
import 'cloud_auth.dart';
import 'password_hasher.dart';

/// Firebase-ээр нэвтэрч, амжилттай бол хэрэглэгчийг SQLite-д хуулна.
/// Интернэтгүй үед өмнө нь энэ утсаар нэвтэрсэн хүн SQLite дахь hash-аар орно.
class AuthRepository {
  AuthRepository(this._db, this._cloud);

  final Database _db;
  final CloudAuth _cloud;

  /// Аппаас бүртгүүлсэн хүн үргэлж «Хэрэглэгч» ролетой.
  Future<AppUser> register({
    required String name,
    required String phone,
    required String password,
  }) async {
    final profile = await _cloud.register(name.trim(), phone.trim(), password);
    return _signIn(await _saveUser(profile, password));
  }

  Future<AppUser> login(String phone, String password) async {
    final AppUser user;
    try {
      final profile = await _cloud.login(phone.trim(), password);
      user = await _saveUser(profile, password);
    } on OfflineException {
      return _signIn(await _loginOffline(phone.trim(), password));
    }
    return _signIn(user);
  }

  /// Өмнө нэвтэрсэн хэрэглэгч, байхгүй бол null.
  Future<AppUser?> currentUser() async {
    final rows = await _db.rawQuery(
      'SELECT u.* FROM users u JOIN session s ON s.user_id = u.id',
    );
    return rows.isEmpty ? null : _toUser(rows.first);
  }

  Future<void> logout() async {
    await _db.delete('session');
    await _cloud.logout();
  }

  Future<AppUser> _loginOffline(String phone, String password) async {
    final rows = await _db.query(
      'users',
      where: 'phone = ? AND password_hash IS NOT NULL',
      whereArgs: [phone],
    );
    if (rows.isEmpty) throw const OfflineException();
    final hash = rows.first['password_hash']! as String;
    if (!await verifyPassword(password, hash)) {
      throw const AppException('Утас эсвэл нууц үг буруу байна');
    }
    return _toUser(rows.first);
  }

  Future<AppUser> _saveUser(Profile profile, String password) async {
    final values = {
      'name': profile.name,
      'phone': profile.phone,
      'role': profile.role.name,
      'password_hash': await hashPassword(password),
    };
    return _db.transaction((txn) async {
      final updated = await txn.update(
        'users',
        values,
        where: 'phone = ?',
        whereArgs: [profile.phone],
      );
      if (updated == 0) await txn.insert('users', values);
      final rows = await txn.query(
        'users',
        where: 'phone = ?',
        whereArgs: [profile.phone],
      );
      return _toUser(rows.single);
    });
  }

  Future<AppUser> _signIn(AppUser user) async {
    await _db.insert('session', {
      'id': 1,
      'user_id': user.id,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    return user;
  }

  AppUser _toUser(Map<String, Object?> row) => AppUser(
    id: row['id']! as int,
    name: row['name']! as String,
    phone: row['phone']! as String,
    role: UserRole.values.byName(row['role']! as String),
  );
}
