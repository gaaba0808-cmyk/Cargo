import 'package:flutter/foundation.dart';

import '../data/auth_repository.dart';
import '../domain/app_user.dart';

/// Хэн нэвтэрснийг хадгална. Өөрчлөгдөхөд router дахин шалгана.
class AuthController extends ChangeNotifier {
  AuthController(this._repository);

  final AuthRepository _repository;

  AppUser? _user;
  AppUser? get user => _user;

  Future<void> restore() async => _setUser(await _repository.currentUser());

  Future<void> login(String phone, String password) async =>
      _setUser(await _repository.login(phone, password));

  Future<void> register(String name, String phone, String password) async =>
      _setUser(
        await _repository.register(
          name: name,
          phone: phone,
          password: password,
        ),
      );

  Future<void> logout() async {
    await _repository.logout();
    _setUser(null);
  }

  void _setUser(AppUser? user) {
    _user = user;
    notifyListeners();
  }
}
