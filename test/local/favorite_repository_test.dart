import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:red_huella/data/local/base_local.dart';
import 'package:red_huella/data/local/favorito_repository_sqlite.dart';
import 'package:red_huella/models/favorito.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();

  test('Persiste favoritos y aísla la misma mascota por usuario', () async {
    final directory = await Directory.systemTemp.createTemp();
    addTearDown(() => directory.delete(recursive: true));
    final local = LocalDatabase(
      factory: databaseFactoryFfi,
      databasePath: '${directory.path}/red_huella.db',
    );
    addTearDown(local.close);
    final repository = SqliteFavoriteRepository(local);
    for (final userId in ['a', 'b']) {
      await repository.agregar(
        Favorito(
          mascotaId: 'luna',
          userId: userId,
          nombre: 'Luna',
          especie: 'Perro',
          fotoUrl: null,
          refugioNombre: 'Refugio',
          fechaAgregado: DateTime(2026),
        ),
      );
    }
    await local.close();
    expect((await repository.listar('a')).single.nombre, 'Luna');
    expect(await repository.esFavorito('a', 'luna'), isTrue);
    await repository.quitar('a', 'luna');
    expect(await repository.listar('a'), isEmpty);
    expect(await repository.esFavorito('b', 'luna'), isTrue);
  });
}
