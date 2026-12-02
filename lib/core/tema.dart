import 'package:material_ui/material_ui.dart';

/// Identidad visual de Red Huella (azul petróleo + verde azulado), tomada de
/// las variables de `src/index.css` del sistema web.
class ColoresRedHuella {
  static const primario = Color(0xFF176B73);
  static const primarioOscuro = Color(0xFF123F4A);
  static const primarioClaro = Color(0xFFE8F4F3);
  static const fondo = Color(0xFFF5F8F8);
  static const texto = Color(0xFF18343B);
  static const textoSecundario = Color(0xFF60757B);
  static const borde = Color(0xFFDCE8E8);
  static const exito = Color(0xFF2E806B);
  static const advertencia = Color(0xFFB27A25);
  static const peligro = Color(0xFFB65757);
}

ThemeData temaRedHuella() {
  final esquema = ColorScheme.fromSeed(
    seedColor: ColoresRedHuella.primario,
    primary: ColoresRedHuella.primario,
    error: ColoresRedHuella.peligro,
    surface: Colors.white,
  );
  return ThemeData(
    colorScheme: esquema,
    scaffoldBackgroundColor: ColoresRedHuella.fondo,
    appBarTheme: const AppBarTheme(
      backgroundColor: ColoresRedHuella.primarioOscuro,
      foregroundColor: Colors.white,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: ColoresRedHuella.borde),
      ),
    ),
  );
}
