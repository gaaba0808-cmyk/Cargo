import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../state/shipments_controller.dart';
import '../widgets/message_view.dart';
import '../widgets/shipment_details.dart';
import '../widgets/submit_form.dart';
import 'weight_form.dart';

class AdminShipmentScreen extends StatelessWidget {
  const AdminShipmentScreen({super.key, required this.trackCode});

  final String trackCode;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Ачааны дэлгэрэнгүй')),
    body: _body(context.watch<ShipmentsController>()),
  );

  Widget _body(ShipmentsController state) {
    final shipment = state.find(trackCode);
    if (shipment == null) {
      return const MessageView(message: 'Ачаа олдсонгүй');
    }
    final next = shipment.status.next;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        if (shipment.status.canSetWeight) ...[
          WeightForm(onSave: (grams) => state.setWeight(trackCode, grams)),
          const SizedBox(height: 16),
        ],
        if (next != null) ...[
          SubmitForm(
            // Төлөв, жин өөрчлөгдөхөд өмнөх алдааны мессежийг арилгана.
            key: ValueKey((shipment.status, shipment.weightGrams)),
            fields: const [],
            submitLabel: '«${next.label}» болгох',
            onSubmit: () => state.advance(trackCode, next),
          ),
          const SizedBox(height: 16),
        ],
        ShipmentDetails(
          shipment: shipment,
          owner: '${shipment.ownerName} · ${shipment.ownerPhone}',
          loadHistory: () => state.history(trackCode),
        ),
      ],
    );
  }
}
