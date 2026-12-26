import 'package:go_router/go_router.dart';

import 'domain/access.dart';
import 'state/auth_controller.dart';
import 'ui/admin/admin_home_screen.dart';
import 'ui/auth/login_screen.dart';
import 'ui/auth/register_screen.dart';
import 'ui/customer/customer_home_screen.dart';

GoRouter createRouter(AuthController auth) => GoRouter(
  initialLocation: loginPath,
  refreshListenable: auth,
  redirect: (context, state) => redirectFor(auth.user, state.matchedLocation),
  routes: [
    GoRoute(path: loginPath, builder: (_, _) => const LoginScreen()),
    GoRoute(path: registerPath, builder: (_, _) => const RegisterScreen()),
    GoRoute(path: customerPath, builder: (_, _) => const CustomerHomeScreen()),
    GoRoute(path: adminPath, builder: (_, _) => const AdminHomeScreen()),
  ],
);
