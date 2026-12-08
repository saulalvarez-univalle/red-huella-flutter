import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/solicitud_adopcion.dart';
import '../viewmodels/request_model.dart';
import '../widgets/form_fields.dart';
import '../widgets/screen_state.dart';

class RequestView extends StatefulWidget {
  const RequestView({super.key, required this.applicantName});

  final String applicantName;

  @override
  State<RequestView> createState() => _RequestViewState();
}

class _RequestViewState extends State<RequestView> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.applicantName);
  final _phone = TextEditingController();
  final _motivation = TextEditingController();
  String? _housing;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _motivation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<RequestModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Solicitud de adopción')),
      body: ScreenState(
        model: model,
        child: FormFields(
          formKey: _form,
          children: [
            InputField('Nombre completo', _name),
            InputField(
              'Teléfono',
              _phone,
              validator: phoneField,
              keyboardType: TextInputType.phone,
            ),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'Tipo de vivienda'),
              items: [
                for (final housing in ['Casa', 'Departamento', 'Otro'])
                  DropdownMenuItem(value: housing, child: Text(housing)),
              ],
              onChanged: model.loading ? null : (value) => _housing = value,
              validator: requiredField,
            ),
            InputField(
              '¿Por qué quieres adoptar?',
              _motivation,
              validator: motivationField,
              maxLines: 4,
            ),
            FilledButton(
              onPressed: model.loading
                  ? null
                  : () async {
                      if (!_form.currentState!.validate()) return;
                      final sent = await model.submit(
                        DatosSolicitante(
                          nombre: _name.text.trim(),
                          telefono: _phone.text.trim(),
                          tipoVivienda: _housing!,
                          motivacion: _motivation.text.trim(),
                        ),
                      );
                      if (!context.mounted || !sent) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Solicitud enviada.')),
                      );
                      context.pushReplacement('/mis-solicitudes');
                    },
              child: const Text('Enviar solicitud'),
            ),
            if (model.duplicate)
              OutlinedButton.icon(
                onPressed: () => context.pushReplacement('/mis-solicitudes'),
                icon: const Icon(Icons.assignment_outlined),
                label: const Text('Ver mis solicitudes'),
              ),
          ],
        ),
      ),
    );
  }
}
