import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/access.dart';
import '../../domain/app_exception.dart';
import '../../domain/shipment.dart';
import '../../state/shipments_controller.dart';
import '../widgets/message_view.dart';
import '../widgets/shipment_details.dart';

class CustomerShipmentScreen extends StatelessWidget {
  const CustomerShipmentScreen({super.key, required this.trackCode});

  final String trackCode;

  Future<void> _delete(BuildContext context, Shipment shipment) async {
    final state = context.read<ShipmentsController>();
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Ачааг устгах уу?'),
        content: Text('${shipment.trackCode} бүртгэл бүрмөсөн устна.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Болих'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Устгах'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await state.delete(trackCode);
      if (context.mounted) context.go(customerPath);
    } on AppException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('Устгаж чадсангүй')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ShipmentsController>();
    final shipment = state.find(trackCode);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ачааны дэлгэрэнгүй'),
        actions: [
          if (shipment != null && shipment.status.canOwnerEdit) ...[
            IconButton(
              tooltip: 'Засах',
              icon: const Icon(Icons.edit),
              onPressed: () =>
                  context.go('$customerPath/shipment/$trackCode/edit'),
            ),
            IconButton(
              tooltip: 'Устгах',
              icon: const Icon(Icons.delete),
              onPressed: () => _delete(context, shipment),
            ),
          ],
        ],
      ),
      body: shipment == null
          ? const MessageView(message: 'Ачаа олдсонгүй')
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                ShipmentDetails(
                  shipment: shipment,
                  loadHistory: () => state.history(trackCode),
                ),
              ],
            ),
    );
  }
}
