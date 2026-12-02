import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../viewmodels/login_model.dart';
import '../viewmodels/session_model.dart';
import '../widgets/form_fields.dart';
import '../widgets/screen_state.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<LoginModel>();
    final sessionError = context.watch<SessionModel>().error;
    return Scaffold(
      appBar: AppBar(title: const Text('Red Huella')),
      body: ScreenState(
        model: model,
        child: FormFields(
          formKey: _form,
          children: [
            Text(
              'Iniciar sesión',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            if (sessionError != null) Text(sessionError),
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
                        await model.submit(_email.text.trim(), _password.text);
                      }
                    },
              child: const Text('Ingresar'),
            ),
            TextButton(
              onPressed: model.loading ? null : () => context.go('/registro'),
              child: const Text('Crear cuenta de adoptante'),
            ),
          ],
        ),
      ),
    );
  }
}
