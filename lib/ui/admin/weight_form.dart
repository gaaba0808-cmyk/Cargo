import 'package:material_ui/material_ui.dart';

import '../../domain/pricing.dart';
import '../../domain/validators.dart';
import '../format.dart';
import '../widgets/submit_form.dart';

/// Жин оруулах форм. Бичиж байх үед үнийг урьдчилан бодож харуулна.
class WeightForm extends StatefulWidget {
  const WeightForm({super.key, required this.onSave});

  final Future<void> Function(int weightGrams) onSave;

  @override
  State<WeightForm> createState() => _WeightFormState();
}

class _WeightFormState extends State<WeightForm> {
  final _weight = TextEditingController();

  @override
  void dispose() {
    _weight.dispose();
    super.dispose();
  }

  String _pricePreview(String text) {
    final grams = parseWeightGrams(text);
    return grams == null
        ? 'Тариф: ${formatPrice(tariffPerKg)}/кг'
        : 'Үнэ: ${formatPrice(calculatePrice(grams))}';
  }

  @override
  Widget build(BuildContext context) => SubmitForm(
    submitLabel: 'Жин хадгалах',
    onSubmit: () => widget.onSave(parseWeightGrams(_weight.text)!),
    fields: [
      TextFormField(
        controller: _weight,
        decoration: const InputDecoration(labelText: 'Жин', suffixText: 'кг'),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        validator: validateWeight,
      ),
      ValueListenableBuilder(
        valueListenable: _weight,
        builder: (_, value, _) => Text(_pricePreview(value.text)),
      ),
    ],
  );
}
