# Datos sintéticos de demostración

Los mismos datos existen en dos entornos:

- **Proyecto real `red-huella-flutter`**: cargados con `node tool/sembrar_nube.mjs`.
  Mismos correos que abajo; la contraseña es distinta y se comparte entre los
  integrantes por fuera del repositorio (está en el `.env` local de Saul).
- **Emuladores locales**: lo que describe el resto de este archivo.

## Emuladores Firebase

Este entorno usa exclusivamente los **emuladores locales de Firebase** con el
identificador de proyecto `demo-redhuella-flutter` (Auth en puerto `9099`,
Firestore en puerto `8085`). No se conecta a ningún proyecto real de Firebase.

## Cómo levantar el entorno local

1. Inicia los emuladores desde la raíz del repositorio (en macOS con Android Studio):

```bash
JAVA_HOME="/Applications/Android Studio.app/Contents/jbr/Contents/Home" \
  firebase emulators:start --only auth,firestore --project demo-redhuella-flutter
```

2. En otra terminal, carga los datos sintéticos con:

```bash
node tool/sembrar_demo.mjs
```

3. Ejecuta la app Flutter apuntando a los emuladores (en emulador Android usa `10.0.2.2` por defecto):

```bash
flutter run --dart-define=USAR_EMULADORES=true
```

## Cuentas de prueba (`@redhuella.test`)

> Estas contraseñas corresponden únicamente a cuentas ficticias creadas en el
> emulador local por `tool/sembrar_demo.mjs`.

| Rol | Correo | Contraseña | Refugio asociado |
|---|---|---|---|
| `Adoptante` | `adoptante@redhuella.test` | `DemoRedHuella2026!` | — |
| `Albergue/Refugio` | `refugio@redhuella.test` | `DemoRedHuella2026!` | `alb-cochabamba` (Verificado) |

## Refugios verificados sembrados (3)

| ID | Nombre | Departamento | Dirección de ejemplo | Estado |
|---|---|---|---|---|
| `alb-cochabamba` | Refugio Patitas del Valle | Cochabamba (`cochabamba`) | Av. América Oeste #450, Zona Cala Cala | `Verificado` (`activo: true`) |
| `alb-lapaz` | Hogar Huellas de Altura | La Paz (`la_paz`) | Calle 18 de Calacoto #210 | `Verificado` (`activo: true`) |
| `alb-santacruz` | Albergue Amigos del Oriente | Santa Cruz (`santa_cruz`) | Av. Banzer 3er Anillo Interno #880 | `Verificado` (`activo: true`) |

## Mascotas sembradas (6)

| ID | Nombre | Especie | Raza | Edad | Refugio | Estado |
|---|---|---|---|---|---|---|
| `mas-luna` | Luna | Perro | Mestizo | 2 años | `alb-cochabamba` | `Disponible` |
| `mas-milo` | Milo | Gato | Atigrado | 1 año | `alb-cochabamba` | `Disponible` |
| `mas-bruno` | Bruno | Perro | Labrador mestizo | 4 años | `alb-lapaz` | `Disponible` |
| `mas-nube` | Nube | Gato | Blanco pelo corto | 2 años | `alb-lapaz` | `Disponible` |
| `mas-canela` | Canela | Perro | Cocker mestizo | 3 años | `alb-santacruz` | `Disponible` |
| `mas-simba` | Simba | Gato | Naranja común | 1 año | `alb-santacruz` | `Disponible` |
