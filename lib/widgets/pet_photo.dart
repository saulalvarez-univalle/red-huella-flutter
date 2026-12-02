import 'dart:io';

import 'package:material_ui/material_ui.dart';

class PetPhoto extends StatelessWidget {
  const PetPhoto(this.url, {super.key});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final fallback = ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const Center(child: Icon(Icons.pets, size: 28)),
    );
    final uri = Uri.tryParse(url ?? '');
    if (uri?.scheme == 'file') {
      return Image.file(
        File.fromUri(uri!),
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      );
    }
    if (uri?.scheme == 'https' || uri?.scheme == 'http') {
      return Image.network(
        url!,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      );
    }
    return fallback;
  }
}
