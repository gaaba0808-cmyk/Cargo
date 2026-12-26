import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/access.dart';
import '../../domain/shipment.dart';
import '../../state/customer_shipments.dart';
import '../format.dart';
import '../widgets/logout_button.dart';
import '../widgets/message_view.dart';

class CustomerHomeScreen extends StatelessWidget {
  const CustomerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Миний ачаа'),
      actions: const [LogoutButton()],
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => context.go('$customerPath/add'),
      icon: const Icon(Icons.add),
      label: const Text('Ачаа нэмэх'),
    ),
    body: _body(context, context.watch<CustomerShipments>()),
  );

  Widget _body(BuildContext context, CustomerShipments state) {
    if (state.hasError) {
      return MessageView(message: 'Ачааг уншиж чадсангүй', onRetry: state.load);
    }
    final shipments = state.shipments;
    if (shipments == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (shipments.isEmpty) {
      return const MessageView(message: 'Бүртгүүлсэн ачаа алга');
    }
    return ListView(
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
              onTap: () => context.go('$customerPath/shipment/${shipment.id}'),
            ),
          ),
      ],
    );
  }
}
