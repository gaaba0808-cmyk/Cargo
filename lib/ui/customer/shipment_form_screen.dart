import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/access.dart';
import '../../domain/shipment.dart';
import '../../domain/validators.dart';
import '../../state/shipments_controller.dart';
import '../widgets/submit_form.dart';

/// [shipment] null бол шинэ ачаа нэмнэ, үгүй бол түүнийг засна.
class ShipmentFormScreen extends StatefulWidget {
  const ShipmentFormScreen({super.key, this.shipment});

  final Shipment? shipment;

  @override
  State<ShipmentFormScreen> createState() => _ShipmentFormScreenState();
}

class _ShipmentFormScreenState extends State<ShipmentFormScreen> {
  late final _trackCode = TextEditingController(
    text: widget.shipment?.trackCode,
  );
  late final _description = TextEditingController(
    text: widget.shipment?.description,
  );

  @override
  void dispose() {
    _trackCode.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final state = context.read<ShipmentsController>();
    final shipment = widget.shipment;
    if (shipment == null) {
      await state.add(_trackCode.text, _description.text);
    } else {
      await state.edit(shipment.trackCode, _trackCode.text, _description.text);
    }
    // Трак код солигдсон байж болох тул дэлгэрэнгүй рүү биш, жагсаалт руу очно.
    if (mounted) context.go(customerPath);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.shipment == null ? 'Ачаа нэмэх' : 'Ачаа засах'),
    ),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        SubmitForm(
          submitLabel: 'Хадгалах',
          onSubmit: _save,
          fields: [
            TextFormField(
              controller: _trackCode,
              decoration: const InputDecoration(labelText: 'Трак код'),
              textCapitalization: TextCapitalization.characters,
              validator: validateTrackCode,
            ),
            TextFormField(
              controller: _description,
              decoration: const InputDecoration(labelText: 'Барааны тайлбар'),
              validator: validateRequired,
            ),
          ],
        ),
      ],
    ),
  );
}
