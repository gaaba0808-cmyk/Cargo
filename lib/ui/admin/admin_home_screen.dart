import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/access.dart';
import '../../domain/shipment_status.dart';
import '../../state/admin_shipments.dart';
import '../format.dart';
import '../widgets/logout_button.dart';
import '../widgets/message_view.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AdminShipments>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Бүх ачаа'),
        actions: const [LogoutButton()],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              onChanged: state.search,
              decoration: const InputDecoration(
                labelText: 'Трак код эсвэл утсаар хайх',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              spacing: 8,
              children: [
                for (final status in [null, ...ShipmentStatus.values])
                  ChoiceChip(
                    label: Text(
                      '${status?.label ?? 'Бүгд'} (${state.count(status)})',
                    ),
                    selected: state.status == status,
                    onSelected: (_) => state.selectStatus(status),
                  ),
              ],
            ),
          ),
          Expanded(child: _list(context, state)),
        ],
      ),
    );
  }

  Widget _list(BuildContext context, AdminShipments state) {
    if (state.hasError) {
      return MessageView(message: 'Ачааг уншиж чадсангүй', onRetry: state.load);
    }
    final items = state.visible;
    if (items == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (items.isEmpty) {
      return const MessageView(message: 'Ачаа олдсонгүй');
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return Card(
          child: ListTile(
            title: Text(item.shipment.trackCode),
            subtitle: Text(
              '${item.ownerName} · ${item.ownerPhone}\n'
              '${item.shipment.status.label}',
            ),
            isThreeLine: true,
            trailing: Text(formatPrice(item.shipment.price)),
            onTap: () => context.go('$adminPath/shipment/${item.shipment.id}'),
          ),
        );
      },
    );
  }
}
