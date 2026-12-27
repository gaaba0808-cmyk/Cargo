import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../state/admin_shipments.dart';
import '../widgets/message_view.dart';
import '../widgets/shipment_details.dart';
import '../widgets/submit_form.dart';
import 'weight_form.dart';

class AdminShipmentScreen extends StatelessWidget {
  const AdminShipmentScreen({super.key, required this.shipmentId});

  final int shipmentId;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Ачааны дэлгэрэнгүй')),
    body: _body(context.watch<AdminShipments>()),
  );

  Widget _body(AdminShipments state) {
    final item = state.byId(shipmentId);
    if (item == null) return const MessageView(message: 'Ачаа олдсонгүй');
    final shipment = item.shipment;
    final next = shipment.status.next;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        if (shipment.status.canSetWeight) ...[
          WeightForm(onSave: (grams) => state.setWeight(shipmentId, grams)),
          const SizedBox(height: 16),
        ],
        if (next != null) ...[
          SubmitForm(
            // Төлөв, жин өөрчлөгдөхөд өмнөх алдааны мессежийг арилгана.
            key: ValueKey((shipment.status, shipment.weightGrams)),
            fields: const [],
            submitLabel: '«${next.label}» болгох',
            onSubmit: () => state.advance(shipmentId, next),
          ),
          const SizedBox(height: 16),
        ],
        ShipmentDetails(
          shipment: shipment,
          owner: '${item.ownerName} · ${item.ownerPhone}',
          loadHistory: () => state.history(shipmentId),
        ),
      ],
    );
  }
}
