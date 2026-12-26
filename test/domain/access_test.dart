import 'package:cargo_app/domain/access.dart';
import 'package:cargo_app/domain/app_user.dart';
import 'package:flutter_test/flutter_test.dart';

AppUser user(UserRole role) =>
    AppUser(id: 1, name: 'Бат', phone: '99112233', role: role);

void main() {
  test('нэвтрээгүй хүн зөвхөн нэвтрэх, бүртгүүлэх хуудас үзнэ', () {
    expect(redirectFor(null, '/login'), isNull);
    expect(redirectFor(null, '/register'), isNull);
    expect(redirectFor(null, '/home'), '/login');
    expect(redirectFor(null, '/admin'), '/login');
  });

  test('хэрэглэгч админы зам руу орж чадахгүй', () {
    final customer = user(UserRole.customer);
    expect(redirectFor(customer, '/home/add'), isNull);
    expect(redirectFor(customer, '/admin'), '/home');
    expect(redirectFor(customer, '/admin/shipment/1'), '/home');
    expect(redirectFor(customer, '/login'), '/home');
  });

  test('админ өөрийн нүүр рүү очно', () {
    final admin = user(UserRole.admin);
    expect(redirectFor(admin, '/admin/shipment/1'), isNull);
    expect(redirectFor(admin, '/home'), '/admin');
  });
}
