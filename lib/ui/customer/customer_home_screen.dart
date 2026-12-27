import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/access.dart';
import '../../domain/shipment.dart';
import '../../state/shipments_controller.dart';
import '../format.dart';
import '../widgets/logout_button.dart';
import '../widgets/refresh_button.dart';
import '../widgets/shipments_body.dart';

class CustomerHomeScreen extends StatelessWidget {
  const CustomerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ShipmentsController>();
    final shipments = state.all ?? [];
    return Scaffold(
      appBar: AppBar(
        title: const Text('Миний ачаа'),
        actions: const [RefreshButton(), LogoutButton()],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('$customerPath/add'),
        icon: const Icon(Icons.add),
        label: const Text('Ачаа нэмэх'),
      ),
      body: ShipmentsBody(
        state: state,
        isEmpty: shipments.isEmpty,
        emptyMessage: 'Бүртгүүлсэн ачаа алга',
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            Card.filled(
              child: ListTile(
                title: const Text('Олгоогүй ачааны нийт төлбөр'),
                trailing: Text(
                  formatPrice(outstandingTotal(shipments)),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ),
            for (final shipment in shipments)
              Card(
                child: ListTile(
                  title: Text(shipment.trackCode),
                  subtitle: Text(shipment.status.label),
                  trailing: Text(formatPrice(shipment.price)),
                  onTap: () => context.go(
                    '$customerPath/shipment/${shipment.trackCode}',
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
