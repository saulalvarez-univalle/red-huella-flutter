import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../viewmodels/refuge_map_model.dart';
import '../widgets/mapa_refugio.dart';
import '../widgets/screen_state.dart';

/// Ubicación del refugio en OpenStreetMap. Muestra nombre y dirección, nunca
/// las coordenadas en texto (regla heredada de Red Huella).
class RefugeMapView extends StatelessWidget {
  const RefugeMapView({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<RefugeMapModel>();
    final refuge = model.refuge;
    return Scaffold(
      appBar: AppBar(
        title: Text(refuge?.nombreRefugio ?? 'Ubicación del refugio'),
      ),
      body: ScreenState(
        model: model,
        retry: model.load,
        child: refuge == null
            ? const SizedBox.shrink()
            : Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.location_on_outlined),
                    title: Text(refuge.direccion),
                    subtitle: Text(refuge.telefonoContacto),
                  ),
                  Expanded(child: MapaRefugio(refugio: refuge)),
                ],
              ),
      ),
    );
  }
}
