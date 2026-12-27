import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'data/app_database.dart';
import 'data/auth_repository.dart';
import 'data/cloud_auth.dart';
import 'data/cloud_shipments.dart';
import 'data/shipment_repository.dart';
import 'router.dart';
import 'state/auth_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  // Офлайн хуулбарыг SQLite хариуцдаг тул Firestore-ийн cache хэрэггүй.
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: false,
  );
  final db = await openAppDatabase();
  final auth = AuthController(AuthRepository(db, CloudAuth()));
  await auth.restore();
  final shipments = ShipmentRepository(db, CloudShipments());
  runApp(CargoApp(auth: auth, shipments: shipments));
}

class CargoApp extends StatefulWidget {
  const CargoApp({super.key, required this.auth, required this.shipments});

  final AuthController auth;
  final ShipmentRepository shipments;

  @override
  State<CargoApp> createState() => _CargoAppState();
}

class _CargoAppState extends State<CargoApp> {
  late final GoRouter _router = createRouter(widget.auth, widget.shipments);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ChangeNotifierProvider.value(
    value: widget.auth,
    child: MaterialApp.router(
      title: 'Карго',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      routerConfig: _router,
    ),
  );
}
