import 'package:flutter_test/flutter_test.dart';
import 'package:red_huella/data/fakes/demo_repositories.dart';
import 'package:red_huella/viewmodels/refuge_map_model.dart';

void main() {
  test('Carga el refugio verificado para el mapa', () async {
    final model = RefugeMapModel(FakeRefugioRepository(), 'refuge-1');
    expect(await model.load(), isTrue);
    expect(model.refuge?.nombreRefugio, 'Patitas del Sur');
    expect(model.error, isNull);
  });

  test('Un refugio inexistente muestra un error claro', () async {
    final model = RefugeMapModel(FakeRefugioRepository(), 'no-existe');
    expect(await model.load(), isFalse);
    expect(model.refuge, isNull);
    expect(model.error, 'No se encontró el refugio.');
  });
}
