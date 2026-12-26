import 'package:material_ui/material_ui.dart';

import '../../domain/app_exception.dart';

/// Талбаруудыг шалгаад [onSubmit]-ийг дуудна. Ажиллаж байх үед товч идэвхгүй,
/// алдаа гарвал мессежийг товчны дээр харуулна.
class SubmitForm extends StatefulWidget {
  const SubmitForm({
    super.key,
    required this.fields,
    required this.submitLabel,
    required this.onSubmit,
  });

  final List<Widget> fields;
  final String submitLabel;
  final Future<void> Function() onSubmit;

  @override
  State<SubmitForm> createState() => _SubmitFormState();
}

class _SubmitFormState extends State<SubmitForm> {
  final _formKey = GlobalKey<FormState>();
  bool _busy = false;
  String? _error;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    String? error;
    try {
      await widget.onSubmit();
    } on AppException catch (e) {
      error = e.message;
    } catch (_) {
      error = 'Алдаа гарлаа. Дахин оролдоно уу';
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) => Form(
    key: _formKey,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        ...widget.fields,
        if (_error != null)
          Text(
            _error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        FilledButton(
          onPressed: _busy ? null : _submit,
          child: Text(_busy ? 'Түр хүлээнэ үү…' : widget.submitLabel),
        ),
      ],
    ),
  );
}
