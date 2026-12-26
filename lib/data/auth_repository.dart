import 'package:sqflite/sqflite.dart';

import '../domain/app_exception.dart';
import '../domain/app_user.dart';
import 'password_hasher.dart';

class AuthRepository {
  AuthRepository(this._db);

  final Database _db;

  /// Аппаас бүртгүүлсэн хүн үргэлж «Хэрэглэгч» ролетой.
  Future<AppUser> register({
    required String name,
    required String phone,
    required String password,
  }) async {
    final hash = await hashPassword(password);
    try {
      final id = await _db.insert('users', {
        'name': name.trim(),
        'phone': phone.trim(),
        'password_hash': hash,
        'role': UserRole.customer.name,
      });
      await _saveSession(id);
      return AppUser(
        id: id,
        name: name.trim(),
        phone: phone.trim(),
        role: UserRole.customer,
      );
    } on DatabaseException catch (e) {
      if (e.isUniqueConstraintError()) {
        throw const AppException('Энэ утас бүртгэлтэй байна');
      }
      rethrow;
    }
  }

  Future<AppUser> login(String phone, String password) async {
    final rows = await _db.query(
      'users',
      where: 'phone = ?',
      whereArgs: [phone.trim()],
    );
    if (rows.isEmpty ||
        !await verifyPassword(
          password,
          rows.first['password_hash']! as String,
        )) {
      throw const AppException('Утас эсвэл нууц үг буруу байна');
    }
    final user = _toUser(rows.first);
    await _saveSession(user.id);
    return user;
  }

  /// Өмнө нэвтэрсэн хэрэглэгч, байхгүй бол null.
  Future<AppUser?> currentUser() async {
    final rows = await _db.rawQuery(
      'SELECT u.* FROM users u JOIN session s ON s.user_id = u.id',
    );
    return rows.isEmpty ? null : _toUser(rows.first);
  }

  Future<void> logout() => _db.delete('session');

  Future<void> _saveSession(int userId) => _db.insert('session', {
    'id': 1,
    'user_id': userId,
  }, conflictAlgorithm: ConflictAlgorithm.replace);

  AppUser _toUser(Map<String, Object?> row) => AppUser(
    id: row['id']! as int,
    name: row['name']! as String,
    phone: row['phone']! as String,
    role: UserRole.values.byName(row['role']! as String),
  );
}
