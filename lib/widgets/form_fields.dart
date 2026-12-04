import 'package:material_ui/material_ui.dart';

String? requiredField(String? value) =>
    value == null || value.trim().isEmpty ? 'Completa este campo.' : null;

String? emailField(String? value) =>
    RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value?.trim() ?? '')
    ? null
    : 'Escribe un correo válido.';

String? passwordField(String? value) =>
    (value?.length ?? 0) >= 6 && value!.trim().isNotEmpty
    ? null
    : 'Usa al menos 6 caracteres.';

String? phoneField(String? value) =>
    RegExp(r'^[67][0-9]{7}$').hasMatch(value?.trim() ?? '')
    ? null
    : 'Escribe 8 dígitos que empiecen con 6 o 7.';

String? motivationField(String? value) => (value?.trim().length ?? 0) >= 20
    ? null
    : 'Escribe al menos 20 caracteres.';

class FormFields extends StatelessWidget {
  const FormFields({super.key, required this.formKey, required this.children});

  final GlobalKey<FormState> formKey;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Form(
    key: formKey,
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final child in children)
            Padding(padding: const EdgeInsets.only(bottom: 16), child: child),
        ],
      ),
    ),
  );
}

class InputField extends StatelessWidget {
  const InputField(
    this.label,
    this.controller, {
    super.key,
    this.validator = requiredField,
    this.keyboardType,
    this.obscureText = false,
    this.maxLines = 1,
  });

  final String label;
  final TextEditingController controller;
  final FormFieldValidator<String> validator;
  final TextInputType? keyboardType;
  final bool obscureText;
  final int maxLines;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: controller,
    decoration: InputDecoration(labelText: label),
    validator: validator,
    keyboardType: keyboardType,
    obscureText: obscureText,
    maxLines: maxLines,
  );
}
