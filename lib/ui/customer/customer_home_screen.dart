import 'package:material_ui/material_ui.dart';

import '../widgets/logout_button.dart';

class CustomerHomeScreen extends StatelessWidget {
  const CustomerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Миний ачаа'),
      actions: const [LogoutButton()],
    ),
    body: const Center(child: Text('Удахгүй')),
  );
}
