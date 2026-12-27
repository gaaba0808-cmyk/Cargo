import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/access.dart';
import '../../domain/shipment.dart';
import '../../domain/shipment_status.dart';
import '../../state/shipments_controller.dart';
import '../format.dart';
import '../widgets/logout_button.dart';
import '../widgets/refresh_button.dart';
import '../widgets/shipments_body.dart';

class AdminHomeScreen extends StatelessWidget {
  const AdminHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ShipmentsController>();
    final shipments = state.visible;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Бүх ачаа'),
        actions: const [RefreshButton(), LogoutButton()],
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
          Expanded(
            child: ShipmentsBody(
              state: state,
              isEmpty: shipments.isEmpty,
              emptyMessage: 'Ачаа олдсонгүй',
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: shipments.length,
                itemBuilder: (context, index) =>
                    _card(context, shipments[index]),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _card(BuildContext context, Shipment shipment) => Card(
    child: ListTile(
      title: Text(shipment.trackCode),
      subtitle: Text(
        '${shipment.ownerName} · ${shipment.ownerPhone}\n'
        '${shipment.status.label}',
      ),
      isThreeLine: true,
      trailing: Text(formatPrice(shipment.price)),
      onTap: () => context.go('$adminPath/shipment/${shipment.trackCode}'),
    ),
  );
}
