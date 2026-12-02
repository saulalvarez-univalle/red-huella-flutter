# Red Huella Flutter

App móvil de adopción responsable de mascotas en Bolivia, construida con
Flutter a partir del sistema web
[Red Huella](https://github.com/saulalvarez-univalle/Sistemas-de-Adopciones).
Proyecto Integrador Final Flutter · Universidad Privada del Valle.

**Integrantes:** Saul Alvarez · Estefania Laredo

| Enlace | Estado |
|---|---|
| Repositorio | https://github.com/saulalvarez-univalle/red-huella-flutter |
| Tablero Trello | _pendiente: se agrega al crear el tablero_ |
| Alcance y backlog | [docs/01_alcance_mvp.md](docs/01_alcance_mvp.md) |
| Registro de uso de IA | [docs/registro_ia.md](docs/registro_ia.md) |

## Funcionalidades (MVP)

Iniciar sesión → consultar mascotas de refugios verificados → ver el refugio
en un mapa OpenStreetMap → registrar una solicitud de adopción en Firestore →
guardar favoritos en SQLite → cerrar sesión. Un refugio de demostración
publica una mascota con foto subida a Cloudinary.

## Tecnologías

| Parte | Tecnología |
|---|---|
| App | Flutter 3.50 (Dart 3.14), MVVM con `provider` |
| Rutas | go_router |
| Sesión | Firebase Authentication |
| Nube | Cloud Firestore (proyecto de demostración `redhuella-flutter-demo`) |
| Local | SQLite con sqflite |
| Mapas | flutter_map + OpenStreetMap |
| Fotos | Cloudinary (subida *unsigned*) |

## Ejecutar

```bash
git clone https://github.com/saulalvarez-univalle/red-huella-flutter.git
cd red-huella-flutter
flutter pub get
flutter run
```

Requiere Flutter 3.50 o superior y un emulador o dispositivo Android.

## Estructura

```
lib/core/               Tema y errores
lib/models/             Modelos de datos
lib/data/repositories/  Contratos (Repository)
lib/data/remote/        Firebase y Cloudinary
lib/data/local/         SQLite
lib/viewmodels/         ViewModels (ChangeNotifier)
lib/views/              Pantallas (View)
lib/widgets/            Piezas reutilizables
docs/                   Alcance, informe, pruebas y registro de IA
entrega/                Material para la entrega en Teams
```

## Seguridad

El repositorio no contiene contraseñas, tokens ni el API Secret de Cloudinary.
Las claves web de Firebase y el `cloud_name`/`upload_preset` de Cloudinary son
públicos por diseño; la seguridad la dan las reglas de Firestore y el preset.
