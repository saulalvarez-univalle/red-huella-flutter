import 'package:material_ui/material_ui.dart';

import 'core/tema.dart';

/// Primera versión (hito 1): arranque con la identidad de Red Huella.
/// La navegación con go_router, la inyección de repositorios y Firebase se
/// integran en el hito 2 desde las ramas de cada componente.
void main() {
  runApp(const RedHuellaApp());
}

class RedHuellaApp extends StatelessWidget {
  const RedHuellaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Red Huella',
      debugShowCheckedModeBanner: false,
      theme: temaRedHuella(),
      home: const PantallaArranque(),
    );
  }
}

class PantallaArranque extends StatelessWidget {
  const PantallaArranque({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.pets, size: 72, color: ColoresRedHuella.primario),
              const SizedBox(height: 16),
              Text('Red Huella',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        color: ColoresRedHuella.primarioOscuro,
                        fontWeight: FontWeight.bold,
                      )),
              const SizedBox(height: 8),
              const Text(
                'Adopción responsable de mascotas en Bolivia',
                textAlign: TextAlign.center,
                style: TextStyle(color: ColoresRedHuella.textoSecundario),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
