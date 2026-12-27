import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'data/shipment_repository.dart';
import 'domain/access.dart';
import 'state/auth_controller.dart';
import 'state/shipments_controller.dart';
import 'ui/admin/admin_home_screen.dart';
import 'ui/admin/admin_shipment_screen.dart';
import 'ui/auth/login_screen.dart';
import 'ui/auth/register_screen.dart';
import 'ui/customer/customer_home_screen.dart';
import 'ui/customer/customer_shipment_screen.dart';
import 'ui/customer/shipment_form_screen.dart';

GoRouter createRouter(AuthController auth, ShipmentRepository shipments) {
  /// Нэг ролийн бүх дэлгэц нэг жагсаалтыг хуваалцана. Гарахад устдаг тул
  /// дараагийн хүнд өмнөх хүний ачаа харагдахгүй.
  ShellRoute roleShell(GoRoute home) => ShellRoute(
    builder: (_, _, child) => ChangeNotifierProvider(
      create: (_) => ShipmentsController(shipments, auth.user!)..load(),
      child: child,
    ),
    routes: [home],
  );

  return GoRouter(
    initialLocation: loginPath,
    refreshListenable: auth,
    redirect: (context, state) => redirectFor(auth.user, state.matchedLocation),
    routes: [
      GoRoute(path: loginPath, builder: (_, _) => const LoginScreen()),
      GoRoute(path: registerPath, builder: (_, _) => const RegisterScreen()),
      roleShell(
        GoRoute(
          path: customerPath,
          builder: (_, _) => const CustomerHomeScreen(),
          routes: [
            GoRoute(path: 'add', builder: (_, _) => const ShipmentFormScreen()),
            GoRoute(
              path: 'shipment/:code',
              builder: (_, state) =>
                  CustomerShipmentScreen(trackCode: _code(state)),
              routes: [
                GoRoute(
                  path: 'edit',
                  builder: (context, state) => ShipmentFormScreen(
                    shipment: context.read<ShipmentsController>().find(
                      _code(state),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      roleShell(
        GoRoute(
          path: adminPath,
          builder: (_, _) => const AdminHomeScreen(),
          routes: [
            GoRoute(
              path: 'shipment/:code',
              builder: (_, state) =>
                  AdminShipmentScreen(trackCode: _code(state)),
            ),
          ],
        ),
      ),
    ],
  );
}

String _code(GoRouterState state) => state.pathParameters['code']!;
