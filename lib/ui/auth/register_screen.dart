import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/validators.dart';
import '../../state/auth_controller.dart';
import '../widgets/submit_form.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Бүртгүүлэх')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        SubmitForm(
          submitLabel: 'Бүртгүүлэх',
          onSubmit: () => context.read<AuthController>().register(
            _name.text,
            _phone.text,
            _password.text,
          ),
          fields: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Нэр'),
              validator: validateRequired,
            ),
            TextFormField(
              controller: _phone,
              decoration: const InputDecoration(labelText: 'Утас'),
              keyboardType: TextInputType.phone,
              validator: validatePhone,
            ),
            TextFormField(
              controller: _password,
              decoration: const InputDecoration(labelText: 'Нууц үг'),
              obscureText: true,
              validator: validatePassword,
            ),
          ],
        ),
      ],
    ),
  );
}
