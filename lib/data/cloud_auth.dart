import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../domain/app_exception.dart';
import '../domain/app_user.dart';
import 'cloud_errors.dart';

typedef Profile = ({String name, String phone, UserRole role});

/// Firebase Auth-аар нэвтрэлт, Firestore-ийн users-ээс роль авна.
class CloudAuth {
  final _auth = FirebaseAuth.instance;
  final _users = FirebaseFirestore.instance.collection('users');

  /// Firebase Auth имэйл шаарддаг тул утсыг имэйл хэлбэрт оруулна.
  String _email(String phone) => '$phone@cargo-5c720.firebaseapp.com';

  Future<Profile> register(String name, String phone, String password) =>
      guardCloud(() async {
        final credential = await _auth.createUserWithEmailAndPassword(
          email: _email(phone),
          password: password,
        );
        final user = credential.user!;
        try {
          await _users.doc(user.uid).set({
            'name': name,
            'phone': phone,
            'role': UserRole.customer.name,
          });
        } catch (_) {
          // Мэдээлэлгүй хагас бүртгэл үлдээхгүй.
          await user.delete();
          rethrow;
        }
        return (name: name, phone: phone, role: UserRole.customer);
      });

  Future<Profile> login(String phone, String password) => guardCloud(() async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: _email(phone),
      password: password,
    );
    final snapshot = await _users
        .doc(credential.user!.uid)
        .get(const GetOptions(source: Source.server));
    final data = snapshot.data();
    if (data == null) {
      throw const AppException('Хэрэглэгчийн мэдээлэл олдсонгүй');
    }
    return (
      name: data['name'] as String,
      phone: data['phone'] as String,
      role: UserRole.values.byName(data['role'] as String),
    );
  });

  Future<void> logout() => _auth.signOut();
}
