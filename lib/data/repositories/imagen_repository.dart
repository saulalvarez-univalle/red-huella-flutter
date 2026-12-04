/// Subida de imágenes a Cloudinary con preset *unsigned*.
///
/// Solo usa `cloud_name` y `upload_preset` (públicos). El API Secret nunca
/// está en la app.
abstract class ImagenRepository {
  /// Sube el archivo local y devuelve la `secure_url` de Cloudinary.
  /// [alProgresar] recibe valores de 0 a 1 cuando hay progreso disponible.
  Future<String> subir(
    String rutaArchivo, {
    void Function(double)? alProgresar,
  });
}
