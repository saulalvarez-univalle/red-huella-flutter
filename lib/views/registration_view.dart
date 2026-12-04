import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../viewmodels/registration_model.dart';
import '../widgets/form_fields.dart';
import '../widgets/screen_state.dart';

class RegistrationView extends StatefulWidget {
  const RegistrationView({super.key});

  @override
  State<RegistrationView> createState() => _RegistrationViewState();
}

class _RegistrationViewState extends State<RegistrationView> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<RegistrationModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Registro de adoptante')),
      body: ScreenState(
        model: model,
        child: FormFields(
          formKey: _form,
          children: [
            InputField('Nombre completo', _name),
            InputField(
              'Correo electrónico',
              _email,
              validator: emailField,
              keyboardType: TextInputType.emailAddress,
            ),
            InputField(
              'Contraseña',
              _password,
              validator: passwordField,
              obscureText: true,
            ),
            FilledButton(
              onPressed: model.loading
                  ? null
                  : () async {
                      if (_form.currentState!.validate()) {
                        await model.submit(
                          _name.text.trim(),
                          _email.text.trim(),
                          _password.text,
                        );
                      }
                    },
              child: const Text('Registrarme'),
            ),
            TextButton(
              onPressed: model.loading ? null : () => context.go('/login'),
              child: const Text('Volver al inicio de sesión'),
            ),
          ],
        ),
      ),
    );
  }
}
