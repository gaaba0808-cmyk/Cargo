import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../state/shipments_controller.dart';

class RefreshButton extends StatelessWidget {
  const RefreshButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Шинэчлэх',
    icon: const Icon(Icons.refresh),
    onPressed: context.read<ShipmentsController>().load,
  );
}
