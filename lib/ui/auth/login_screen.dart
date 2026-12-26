import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../domain/access.dart';
import '../../domain/validators.dart';
import '../../state/auth_controller.dart';
import '../widgets/submit_form.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _phone = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Карго')),
    body: ListView(
      padding: const EdgeInsets.all(24),
      children: [
        SubmitForm(
          submitLabel: 'Нэвтрэх',
          onSubmit: () =>
              context.read<AuthController>().login(_phone.text, _password.text),
          fields: [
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
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => context.push(registerPath),
          child: const Text('Шинээр бүртгүүлэх'),
        ),
      ],
    ),
  );
}
