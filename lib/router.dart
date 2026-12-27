import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'data/shipment_repository.dart';
import 'domain/access.dart';
import 'state/admin_shipments.dart';
import 'state/auth_controller.dart';
import 'state/customer_shipments.dart';
import 'ui/admin/admin_home_screen.dart';
import 'ui/admin/admin_shipment_screen.dart';
import 'ui/auth/login_screen.dart';
import 'ui/auth/register_screen.dart';
import 'ui/customer/customer_home_screen.dart';
import 'ui/customer/customer_shipment_screen.dart';
import 'ui/customer/shipment_form_screen.dart';

GoRouter createRouter(AuthController auth, ShipmentRepository shipments) =>
    GoRouter(
      initialLocation: loginPath,
      refreshListenable: auth,
      redirect: (context, state) =>
          redirectFor(auth.user, state.matchedLocation),
      routes: [
        GoRoute(path: loginPath, builder: (_, _) => const LoginScreen()),
        GoRoute(path: registerPath, builder: (_, _) => const RegisterScreen()),
        // Хэрэглэгчийн бүх дэлгэц нэг жагсаалтыг хуваалцана. Гарахад устдаг тул
        // дараагийн хэрэглэгчид өмнөх хүний ачаа харагдахгүй.
        ShellRoute(
          builder: (_, _, child) => ChangeNotifierProvider(
            create: (_) => CustomerShipments(shipments, auth.user!.id)..load(),
            child: child,
          ),
          routes: [
            GoRoute(
              path: customerPath,
              builder: (_, _) => const CustomerHomeScreen(),
              routes: [
                GoRoute(
                  path: 'add',
                  builder: (_, _) => const ShipmentFormScreen(),
                ),
                GoRoute(
                  path: 'shipment/:id',
                  builder: (_, state) =>
                      CustomerShipmentScreen(shipmentId: _id(state)),
                  routes: [
                    GoRoute(
                      path: 'edit',
                      builder: (context, state) => ShipmentFormScreen(
                        shipment: context.read<CustomerShipments>().byId(
                          _id(state),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        ShellRoute(
          builder: (_, _, child) => ChangeNotifierProvider(
            create: (_) => AdminShipments(shipments)..load(),
            child: child,
          ),
          routes: [
            GoRoute(
              path: adminPath,
              builder: (_, _) => const AdminHomeScreen(),
              routes: [
                GoRoute(
                  path: 'shipment/:id',
                  builder: (_, state) =>
                      AdminShipmentScreen(shipmentId: _id(state)),
                ),
              ],
            ),
          ],
        ),
      ],
    );

int _id(GoRouterState state) => int.tryParse(state.pathParameters['id']!) ?? -1;
