import 'package:material_ui/material_ui.dart';

import '../../domain/shipment.dart';
import '../format.dart';
import 'message_view.dart';

/// Ачааны мэдээлэл ба төлөвийн түүх.
class ShipmentDetails extends StatefulWidget {
  const ShipmentDetails({
    super.key,
    required this.shipment,
    required this.loadHistory,
    this.owner,
  });

  final Shipment shipment;

  /// Эзний нэр, утас. Зөвхөн админд харуулна.
  final String? owner;
  final Future<List<StatusChange>> Function() loadHistory;

  @override
  State<ShipmentDetails> createState() => _ShipmentDetailsState();
}

class _ShipmentDetailsState extends State<ShipmentDetails> {
  late Future<List<StatusChange>> _history = widget.loadHistory();

  @override
  void didUpdateWidget(ShipmentDetails old) {
    super.didUpdateWidget(old);
    if (old.shipment.status != widget.shipment.status) _reload();
  }

  void _reload() => _history = widget.loadHistory();

  @override
  Widget build(BuildContext context) {
    final shipment = widget.shipment;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _row('Трак код', shipment.trackCode),
        _row('Тайлбар', shipment.description),
        if (widget.owner != null) _row('Эзэн', widget.owner!),
        _row('Төлөв', shipment.status.label),
        _row('Жин', formatWeight(shipment.weightGrams)),
        _row('Үнэ', formatPrice(shipment.price)),
        const Divider(height: 32),
        Text('Төлөвийн түүх', style: Theme.of(context).textTheme.titleMedium),
        FutureBuilder(
          future: _history,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const LinearProgressIndicator();
            }
            if (snapshot.hasError) {
              return MessageView(
                message: 'Түүхийг уншиж чадсангүй',
                onRetry: () => setState(_reload),
              );
            }
            return Column(
              children: [
                for (final change in snapshot.data!)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.check_circle_outline),
                    title: Text(change.status.label),
                    subtitle: Text(formatDate(change.changedAt)),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _row(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 100, child: Text(label)),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ],
    ),
  );
}
