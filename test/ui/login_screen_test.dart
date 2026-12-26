import 'package:cargo_app/data/auth_repository.dart';
import 'package:cargo_app/data/shipment_repository.dart';
import 'package:cargo_app/domain/app_exception.dart';
import 'package:cargo_app/domain/app_user.dart';
import 'package:cargo_app/main.dart';
import 'package:cargo_app/state/auth_controller.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FakeAuthRepository extends Fake implements AuthRepository {
  @override
  Future<AppUser> login(String phone, String password) async =>
      throw const AppException('Утас эсвэл нууц үг буруу байна');
}

class _FakeShipmentRepository extends Fake implements ShipmentRepository {}

void main() {
  testWidgets('нэвтрэх форм шалгалтын болон нэвтрэлтийн алдааг харуулна', (
    tester,
  ) async {
    final auth = AuthController(_FakeAuthRepository());
    addTearDown(auth.dispose);
    await tester.pumpWidget(
      CargoApp(auth: auth, shipments: _FakeShipmentRepository()),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Нэвтрэх'));
    await tester.pump();
    expect(find.text('Утас 8 оронтой, 6–9-өөр эхэлнэ'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, '99112233');
    await tester.enterText(find.byType(TextFormField).last, 'wrong123');
    await tester.tap(find.text('Нэвтрэх'));
    await tester.pumpAndSettle();
    expect(find.text('Утас эсвэл нууц үг буруу байна'), findsOneWidget);
  });
}
