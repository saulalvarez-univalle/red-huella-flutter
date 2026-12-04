import 'package:path/path.dart' as path;
import 'package:sqflite/sqflite.dart';

class LocalDatabase {
  LocalDatabase({DatabaseFactory? factory, this.databasePath})
    : _factory = factory ?? databaseFactory;

  final DatabaseFactory _factory;
  final String? databasePath;
  Future<Database>? _opening;

  Future<Database> get database => _opening ??= _open();

  Future<Database> _open() async {
    try {
      return await _factory.openDatabase(
        databasePath ??
            path.join(await _factory.getDatabasesPath(), 'red_huella.db'),
        options: OpenDatabaseOptions(
          version: 1,
          onCreate: (db, version) async {
            await db.execute('''
              CREATE TABLE favoritos (
                user_id TEXT NOT NULL,
                mascota_id TEXT NOT NULL,
                nombre TEXT NOT NULL,
                especie TEXT NOT NULL,
                foto_url TEXT,
                refugio_nombre TEXT NOT NULL,
                fecha_agregado INTEGER NOT NULL,
                PRIMARY KEY (user_id, mascota_id)
              )
            ''');
          },
        ),
      );
    } catch (_) {
      _opening = null;
      rethrow;
    }
  }

  Future<void> close() async {
    final opening = _opening;
    if (opening == null) return;
    try {
      await (await opening).close();
    } finally {
      _opening = null;
    }
  }
}
