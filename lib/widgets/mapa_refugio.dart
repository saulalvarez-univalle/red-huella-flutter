import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';

import '../core/tema.dart';
import '../models/refugio.dart';

/// Mapa de OpenStreetMap que muestra la ubicación aproximada de un [Refugio]
/// con su marcador y la atribución legal visible.
///
/// Regla heredada de Red Huella: nunca se muestran la latitud ni la longitud
/// como texto en pantalla.
class MapaRefugio extends StatelessWidget {
  const MapaRefugio({
    super.key,
    required this.refugio,
    this.zoomInicial = 15,
    this.tileProvider,
  });

  static const String userAgentPackageName = 'bo.edu.univalle.red_huella';
  static const String plantillaTeselasOsm =
      'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const String textoAtribucionOsm = '© OpenStreetMap contributors';

  final Refugio refugio;
  final double zoomInicial;
  final TileProvider? tileProvider;

  @override
  Widget build(BuildContext context) {
    final ubicacion = LatLng(refugio.latitud, refugio.longitud);

    return FlutterMap(
      options: MapOptions(
        initialCenter: ubicacion,
        initialZoom: zoomInicial,
        minZoom: 5,
        maxZoom: 18,
      ),
      children: [
        TileLayer(
          urlTemplate: plantillaTeselasOsm,
          userAgentPackageName: userAgentPackageName,
          tileProvider: tileProvider,
        ),
        MarkerLayer(
          markers: [
            Marker(
              point: ubicacion,
              width: 48,
              height: 48,
              alignment: Alignment.topCenter,
              child: Tooltip(
                message: refugio.nombreRefugio,
                child: const Icon(
                  Icons.location_pin,
                  size: 44,
                  color: ColoresRedHuella.primario,
                  semanticLabel: 'Ubicación del refugio',
                ),
              ),
            ),
          ],
        ),
        // RichAttributionWidget fue deprecado en flutter_map 8.4 en favor de
        // ExpandableAttributionLayer; se conserva por el encargo del sprint.
        // ignore: deprecated_member_use
        RichAttributionWidget(
          showFlutterMapAttribution: false,
          attributions: [
            // ignore: deprecated_member_use
            LogoSourceAttribution(
              DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  child: Text(
                    textoAtribucionOsm,
                    style: TextStyle(
                      fontSize: 11,
                      color: ColoresRedHuella.texto,
                    ),
                  ),
                ),
              ),
            ),
            // ignore: deprecated_member_use
            const TextSourceAttribution('OpenStreetMap contributors'),
          ],
        ),
      ],
    );
  }
}
