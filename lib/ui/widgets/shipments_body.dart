import 'package:material_ui/material_ui.dart';

import '../../state/shipments_controller.dart';
import 'message_view.dart';

/// Жагсаалтын ачаалж буй, алдаатай, хоосон төлөв ба офлайн анхааруулга.
/// Өгөгдөлтэй үед [child]-ийг харуулна.
class ShipmentsBody extends StatelessWidget {
  const ShipmentsBody({
    super.key,
    required this.state,
    required this.isEmpty,
    required this.emptyMessage,
    required this.child,
  });

  final ShipmentsController state;
  final bool isEmpty;
  final String emptyMessage;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (state.hasError) {
      return MessageView(message: 'Ачааг уншиж чадсангүй', onRetry: state.load);
    }
    if (state.all == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return Column(
      children: [
        if (state.isOffline)
          ListTile(
            leading: const Icon(Icons.cloud_off),
            title: const Text('Интернэтгүй: хадгалсан өгөгдөл'),
            trailing: TextButton(
              onPressed: state.load,
              child: const Text('Шинэчлэх'),
            ),
          ),
        Expanded(child: isEmpty ? MessageView(message: emptyMessage) : child),
      ],
    );
  }
}
