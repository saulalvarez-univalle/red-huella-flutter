import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:red_huella/models/refugio.dart';
import 'package:red_huella/widgets/mapa_refugio.dart';

/// PNG transparente de 1x1 para renderizar teselas sin realizar tráfico de red.
final Uint8List _pngTransparente = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

class _TileProviderMemoria extends TileProvider {
  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) {
    return MemoryImage(_pngTransparente);
  }
}

void main() {
  const refugioDemo = Refugio(
    id: 'alb-cochabamba',
    userId: 'uid-refugio-demo',
    nombreRefugio: 'Refugio Patitas del Valle',
    descripcion: 'Refugio de prueba en Cochabamba',
    direccion: 'Av. América Oeste #450',
    telefonoContacto: '70712345',
    departamentoId: 'cochabamba',
    latitud: -17.3765,
    longitud: -66.1618,
    estadoVerificacion: 'Verificado',
    activo: true,
  );

  testWidgets(
    'MapaRefugio muestra marcador, atribución OSM visible y ninguna coordenada en texto',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SizedBox(
              width: 400,
              height: 400,
              child: MapaRefugio(
                refugio: refugioDemo,
                tileProvider: _TileProviderMemoria(),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byType(FlutterMap), findsOneWidget);
      expect(find.byIcon(Icons.location_pin), findsOneWidget);
      // ignore: deprecated_member_use
      expect(find.byType(RichAttributionWidget), findsOneWidget);
      expect(
        find.text('© OpenStreetMap contributors'),
        findsAtLeastNWidgets(1),
      );

      final tileLayer = tester.widget<TileLayer>(find.byType(TileLayer));
      expect(MapaRefugio.userAgentPackageName, 'bo.edu.univalle.red_huella');
      expect(
        tileLayer.urlTemplate,
        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
      );

      // Regla de Red Huella: nunca exponer latitud/longitud como texto.
      expect(find.textContaining('-17.3765'), findsNothing);
      expect(find.textContaining('-66.1618'), findsNothing);
    },
  );
}
