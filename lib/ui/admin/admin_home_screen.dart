import 'package:material_ui/material_ui.dart';

import '../widgets/logout_button.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Бүх ачаа'),
      actions: const [LogoutButton()],
    ),
    body: const Center(child: Text('Удахгүй')),
  );
}
