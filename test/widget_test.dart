import 'package:flutter_test/flutter_test.dart';

import 'package:red_huella/main.dart';

void main() {
  testWidgets('Si Firebase no arranca se muestra un mensaje claro', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ErrorDeArranque(
        mensaje: 'No se pudo inicializar la conexión con Firebase.',
      ),
    );
    expect(
      find.text('No se pudo inicializar la conexión con Firebase.'),
      findsOneWidget,
    );
  });
}
