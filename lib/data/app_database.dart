import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../domain/app_user.dart';
import 'password_hasher.dart';

/// Туршилтын админ. Сан анх үүсэхэд бүртгэгдэнэ. Firebase дээр мөн адил
/// утас, нууц үгтэй бүртгэл байна.
const adminPhone = '99000000';
const adminPassword = 'admin123';

Future<Database> openAppDatabase() async => openDatabaseAt(
  databaseFactory,
  p.join(await getDatabasesPath(), 'cargo.db'),
);

/// Тест өөр [factory], санах ойн зам өгч дууддаг.
Future<Database> openDatabaseAt(DatabaseFactory factory, String path) =>
    factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 2,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: _create,
        onUpgrade: (db, _, version) async {
          // v1 нь Firebase-ээс өмнөх туршилтын хувилбар байсан.
          for (final table in [
            'session',
            'status_history',
            'shipments',
            'users',
          ]) {
            await db.execute('DROP TABLE $table');
          }
          await _create(db, version);
        },
      ),
    );

Future<void> _create(Database db, int version) async {
  await db.execute('''
    CREATE TABLE users (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      name TEXT NOT NULL,
      phone TEXT NOT NULL UNIQUE,
      password_hash TEXT,
      role TEXT NOT NULL CHECK (role IN ('customer', 'admin'))
    )''');
  await db.execute('''
    CREATE TABLE shipments (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      owner_id INTEGER NOT NULL REFERENCES users(id),
      track_code TEXT NOT NULL UNIQUE,
      description TEXT NOT NULL,
      weight_grams INTEGER CHECK (weight_grams BETWEEN 1 AND 1000000),
      price INTEGER,
      status TEXT NOT NULL
    )''');
  await db.execute('CREATE INDEX idx_shipments_owner ON shipments(owner_id)');
  await db.execute('''
    CREATE TABLE status_history (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      shipment_id INTEGER NOT NULL REFERENCES shipments(id) ON DELETE CASCADE,
      status TEXT NOT NULL,
      changed_at INTEGER NOT NULL,
      UNIQUE (shipment_id, status)
    )''');
  // Нэвтэрсэн хэрэглэгчийг санах, үргэлж ганц мөртэй хүснэгт.
  await db.execute('''
    CREATE TABLE session (
      id INTEGER PRIMARY KEY CHECK (id = 1),
      user_id INTEGER NOT NULL REFERENCES users(id)
    )''');
  await db.insert('users', {
    'name': 'Админ',
    'phone': adminPhone,
    'password_hash': await hashPassword(adminPassword),
    'role': UserRole.admin.name,
  });
}
