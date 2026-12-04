import 'package:material_ui/material_ui.dart';

class RefugeMapView extends StatelessWidget {
  const RefugeMapView({super.key, required this.refugeId});

  final String refugeId;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Ubicación del refugio')),
    body: const Padding(
      padding: EdgeInsets.all(20),
      // TODO integrar MapaRefugio
      child: Placeholder(),
    ),
  );
}
