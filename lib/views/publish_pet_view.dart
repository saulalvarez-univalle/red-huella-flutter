import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/mascota.dart';
import '../viewmodels/publish_pet_model.dart';
import '../widgets/form_fields.dart';
import '../widgets/screen_state.dart';

class PublishPetView extends StatefulWidget {
  const PublishPetView({super.key});

  @override
  State<PublishPetView> createState() => _PublishPetViewState();
}

class _PublishPetViewState extends State<PublishPetView> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _species = TextEditingController();
  final _breed = TextEditingController();
  final _age = TextEditingController();
  final _sex = TextEditingController();
  final _size = TextEditingController();
  final _description = TextEditingController();

  @override
  void dispose() {
    for (final field in [
      _name,
      _species,
      _breed,
      _age,
      _sex,
      _size,
      _description,
    ]) {
      field.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<PublishPetModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Publicar mascota')),
      body: ScreenState(
        model: model,
        child: FormFields(
          formKey: _form,
          children: [
            InputField('Nombre', _name),
            InputField('Especie', _species),
            InputField('Raza', _breed),
            InputField(
              'Edad aproximada (años)',
              _age,
              keyboardType: TextInputType.number,
              validator: (value) {
                final age = int.tryParse(value?.trim() ?? '');
                return age == null || age < 0
                    ? 'Escribe una edad entera de 0 o más.'
                    : null;
              },
            ),
            InputField('Sexo', _sex),
            InputField('Tamaño', _size),
            InputField('Descripción', _description, maxLines: 3),
            FormField<String>(
              validator: (_) => model.photo == null ? 'Elige una foto.' : null,
              builder: (field) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  OutlinedButton.icon(
                    onPressed: model.loading
                        ? null
                        : () async {
                            await model.pickPhoto();
                            if (field.mounted) {
                              field.didChange(model.photo?.path);
                            }
                          },
                    icon: const Icon(Icons.photo_library_outlined),
                    label: Text(
                      model.photo == null ? 'Elegir foto' : 'Cambiar foto',
                    ),
                  ),
                  if (model.photo case final photo?) Text(photo.name),
                  if (field.errorText case final error?)
                    Text(
                      error,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                ],
              ),
            ),
            FilledButton(
              onPressed: model.loading
                  ? null
                  : () async {
                      if (!_form.currentState!.validate()) return;
                      final published = await model.submit(
                        NuevaMascota(
                          nombre: _name.text.trim(),
                          especie: _species.text.trim(),
                          raza: _breed.text.trim(),
                          edadAproximada: int.parse(_age.text.trim()),
                          sexo: _sex.text.trim(),
                          tamano: _size.text.trim(),
                          descripcion: _description.text.trim(),
                          fotoUrl: '',
                        ),
                      );
                      if (!published || !context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Mascota publicada.')),
                      );
                      if (context.canPop()) {
                        context.pop(true);
                      } else {
                        context.go('/mascotas');
                      }
                    },
              child: const Text('Publicar'),
            ),
          ],
        ),
      ),
    );
  }
}
