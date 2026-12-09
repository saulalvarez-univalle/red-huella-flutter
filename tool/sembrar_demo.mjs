// Carga datos sintéticos en los emuladores locales de Firebase para Red Huella
// Flutter (proyecto "demo-redhuella-flutter").
//
// Solo opera contra los emuladores locales (Auth 9099 y Firestore 8085) y
// nunca toca ningún proyecto real de Firebase.
//
// Uso:
//   1. Iniciar emuladores:
//      JAVA_HOME="/Applications/Android Studio.app/Contents/jbr/Contents/Home" \
//        firebase emulators:start --only auth,firestore --project demo-redhuella-flutter
//   2. Ejecutar semilla:
//      node tool/sembrar_demo.mjs

import { pathToFileURL } from "node:url";

export const PROYECTO = "demo-redhuella-flutter";
const PUERTO_AUTH = process.env.AUTH_EMULATOR_PORT || "9099";
const PUERTO_FIRESTORE = process.env.FIRESTORE_EMULATOR_PORT || "8085";
export const AUTH_URL = `http://127.0.0.1:${PUERTO_AUTH}`;
export const FIRESTORE_URL = `http://127.0.0.1:${PUERTO_FIRESTORE}`;

// Contraseña exclusiva de las cuentas sintéticas del entorno de emuladores.
export const CLAVE_DEMO = "DemoRedHuella2026!";

// "Bearer owner" solo existe en el emulador local para preparar datos iniciales.
const CABECERAS_EMULADOR = {
  "Content-Type": "application/json",
  Authorization: "Bearer owner",
};

export const CUENTAS_DEMO = {
  adoptante: {
    email: "adoptante@redhuella.test",
    nombreCompleto: "Camila Rojas (Demo)",
    rol: "Adoptante",
  },
  refugio: {
    email: "refugio@redhuella.test",
    nombreCompleto: "Responsable Patitas del Valle (Demo)",
    rol: "Albergue/Refugio",
  },
};

function aValorFirestore(valor) {
  if (valor === null || valor === undefined) {
    return { nullValue: null };
  }
  if (valor instanceof Date) {
    return { timestampValue: valor.toISOString() };
  }
  if (Array.isArray(valor)) {
    return { arrayValue: { values: valor.map(aValorFirestore) } };
  }
  if (typeof valor === "boolean") {
    return { booleanValue: valor };
  }
  if (typeof valor === "number") {
    return Number.isInteger(valor)
      ? { integerValue: String(valor) }
      : { doubleValue: valor };
  }
  if (typeof valor === "object") {
    return { mapValue: { fields: aCamposFirestore(valor) } };
  }
  return { stringValue: String(valor) };
}

export function aCamposFirestore(objeto) {
  const campos = {};
  for (const [clave, valor] of Object.entries(objeto)) {
    campos[clave] = aValorFirestore(valor);
  }
  return campos;
}

export async function escribirDocumento(coleccion, id, datos) {
  const url =
    `${FIRESTORE_URL}/v1/projects/${PROYECTO}` +
    `/databases/(default)/documents/${coleccion}/${id}`;

  const respuesta = await fetch(url, {
    method: "PATCH",
    headers: CABECERAS_EMULADOR,
    body: JSON.stringify({ fields: aCamposFirestore(datos) }),
  });

  if (!respuesta.ok) {
    throw new Error(
      `No se pudo escribir ${coleccion}/${id}: ${await respuesta.text()}`
    );
  }
}

export async function crearCuentaAuth(email, password = CLAVE_DEMO) {
  const respuesta = await fetch(
    `${AUTH_URL}/identitytoolkit.googleapis.com/v1/accounts:signUp?key=demo`,
    {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({
        email,
        password,
        returnSecureToken: true,
      }),
    }
  );

  const datos = await respuesta.json();
  if (!respuesta.ok) {
    throw new Error(`No se pudo crear ${email}: ${JSON.stringify(datos)}`);
  }
  return datos.localId;
}

export async function vaciarEmuladores() {
  const respFs = await fetch(
    `${FIRESTORE_URL}/emulator/v1/projects/${PROYECTO}/databases/(default)/documents`,
    { method: "DELETE" }
  );
  if (!respFs.ok) {
    throw new Error(`No se pudo limpiar Firestore: ${await respFs.text()}`);
  }

  const respAuth = await fetch(
    `${AUTH_URL}/emulator/v1/projects/${PROYECTO}/accounts`,
    { method: "DELETE" }
  );
  if (!respAuth.ok) {
    throw new Error(`No se pudo limpiar Auth: ${await respAuth.text()}`);
  }
}

export async function sembrarDemo() {
  await vaciarEmuladores();

  const ahora = new Date();
  const uids = {};

  for (const [alias, cuenta] of Object.entries(CUENTAS_DEMO)) {
    const uid = await crearCuentaAuth(cuenta.email);
    uids[alias] = uid;
    await escribirDocumento("users", uid, perfilDemo(uid, cuenta, ahora));
  }

  const { refugios, mascotas } = catalogoDemo(uids, ahora);
  for (const { id, ...datos } of refugios) {
    await escribirDocumento("albergues", id, datos);
  }
  for (const { id, ...datos } of mascotas) {
    await escribirDocumento("mascotas", id, datos);
  }

  return { uids, refugios: refugios.length, mascotas: mascotas.length };
}

// Perfil de Firestore de una cuenta de demostración.
export function perfilDemo(uid, cuenta, ahora) {
  return {
    uid,
    nombreCompleto: cuenta.nombreCompleto,
    email: cuenta.email,
    rol: cuenta.rol,
    estadoCuenta: "Activo",
    fechaRegistro: ahora,
  };
}

// Refugios y mascotas sintéticos. Los usan la semilla de los emuladores y la
// del proyecto en la nube (tool/sembrar_nube.mjs), para que ambos entornos
// muestren lo mismo.
export function catalogoDemo(uids, ahora) {
  // 3 refugios verificados en Cochabamba, La Paz y Santa Cruz.
  const refugios = [
    {
      id: "alb-cochabamba",
      userId: uids.refugio,
      nombreRefugio: "Refugio Patitas del Valle",
      descripcion:
        "Refugio dedicado al rescate y rehabilitación de perros y gatos en Cochabamba.",
      direccion: "Av. América Oeste #450, Zona Cala Cala, Cochabamba",
      telefonoContacto: "70712345",
      departamentoId: "cochabamba",
      latitud: -17.3765,
      longitud: -66.1618,
      estadoVerificacion: "Verificado",
      activo: true,
    },
    {
      id: "alb-lapaz",
      userId: "uid-refugio-lapaz-demo",
      nombreRefugio: "Hogar Huellas de Altura",
      descripcion:
        "Albergue comunitario de adopción responsable en la zona sur de La Paz.",
      direccion: "Calle 18 de Calacoto #210, La Paz",
      telefonoContacto: "71234567",
      departamentoId: "la_paz",
      latitud: -16.5396,
      longitud: -68.0812,
      estadoVerificacion: "Verificado",
      activo: true,
    },
    {
      id: "alb-santacruz",
      userId: "uid-refugio-santacruz-demo",
      nombreRefugio: "Albergue Amigos del Oriente",
      descripcion:
        "Espacio solidario para mascotas rescatadas en busca de familia en Santa Cruz.",
      direccion: "Av. Banzer 3er Anillo Interno #880, Santa Cruz de la Sierra",
      telefonoContacto: "76543210",
      departamentoId: "santa_cruz",
      latitud: -17.7586,
      longitud: -63.1764,
      estadoVerificacion: "Verificado",
      activo: true,
    },
  ];

  // 12 mascotas con fotos públicas de ejemplo (4 por refugio).
  const mascotas = [
    {
      id: "mas-luna",
      albergueId: "alb-cochabamba",
      nombre: "Luna",
      especie: "Perro",
      raza: "Mestizo",
      edadAproximada: 2,
      sexo: "Hembra",
      tamano: "Mediano",
      descripcion:
        "Perrita cariñosa y juguetona, vacunada y acostumbrada a pasear con correa.",
      fotosUrls: [
        "https://images.unsplash.com/photo-1543466835-00a7907e9de1?auto=format&fit=crop&w=800&q=80",
      ],
      estadoAdopcion: "Disponible",
      activo: true,
      fechaRegistro: new Date(ahora.getTime() - 1000 * 60 * 60 * 6),
    },
    {
      id: "mas-milo",
      albergueId: "alb-cochabamba",
      nombre: "Milo",
      especie: "Gato",
      raza: "Atigrado",
      edadAproximada: 1,
      sexo: "Macho",
      tamano: "Pequeño",
      descripcion:
        "Gatito curioso y tranquilo, ideal para departamento. Usa arenero y está desparasitado.",
      fotosUrls: [
        "https://images.unsplash.com/photo-1514888286974-6c03e2ca1dba?auto=format&fit=crop&w=800&q=80",
      ],
      estadoAdopcion: "Disponible",
      activo: true,
      fechaRegistro: new Date(ahora.getTime() - 1000 * 60 * 60 * 5),
    },
    {
      id: "mas-bruno",
      albergueId: "alb-lapaz",
      nombre: "Bruno",
      especie: "Perro",
      raza: "Labrador mestizo",
      edadAproximada: 4,
      sexo: "Macho",
      tamano: "Grande",
      descripcion:
        "Compañero fiel y muy sociable con niños. Disfruta las caminatas diarias.",
      fotosUrls: [
        "https://images.unsplash.com/photo-1587300003388-59208cc962cb?auto=format&fit=crop&w=800&q=80",
      ],
      estadoAdopcion: "Disponible",
      activo: true,
      fechaRegistro: new Date(ahora.getTime() - 1000 * 60 * 60 * 4),
    },
    {
      id: "mas-nube",
      albergueId: "alb-lapaz",
      nombre: "Nube",
      especie: "Gato",
      raza: "Blanco pelo corto",
      edadAproximada: 2,
      sexo: "Hembra",
      tamano: "Pequeño",
      descripcion:
        "Gata dulce y observadora, esterilizada y lista para un hogar tranquilo.",
      fotosUrls: [
        "https://images.unsplash.com/photo-1573865526739-10659fec78a5?auto=format&fit=crop&w=800&q=80",
      ],
      estadoAdopcion: "Disponible",
      activo: true,
      fechaRegistro: new Date(ahora.getTime() - 1000 * 60 * 60 * 3),
    },
    {
      id: "mas-canela",
      albergueId: "alb-santacruz",
      nombre: "Canela",
      especie: "Perro",
      raza: "Cocker mestizo",
      edadAproximada: 3,
      sexo: "Hembra",
      tamano: "Mediano",
      descripcion:
        "Alegre, obediente y muy atenta. Se lleva bien con otros perros tranquilos.",
      fotosUrls: [
        "https://images.unsplash.com/photo-1537151625747-768eb6cf92b2?auto=format&fit=crop&w=800&q=80",
      ],
      estadoAdopcion: "Disponible",
      activo: true,
      fechaRegistro: new Date(ahora.getTime() - 1000 * 60 * 60 * 2),
    },
    {
      id: "mas-simba",
      albergueId: "alb-santacruz",
      nombre: "Simba",
      especie: "Gato",
      raza: "Naranja común",
      edadAproximada: 1,
      sexo: "Macho",
      tamano: "Pequeño",
      descripcion:
        "Gatito juguetón y afectuoso, rescatado de cachorro y criado en hogar temporal.",
      fotosUrls: [
        "https://images.unsplash.com/photo-1495360010541-f48722b34f7d?auto=format&fit=crop&w=800&q=80",
      ],
      estadoAdopcion: "Disponible",
      activo: true,
      fechaRegistro: new Date(ahora.getTime() - 1000 * 60 * 60),
    },
    {
      id: "mas-rocky",
      albergueId: "alb-cochabamba",
      nombre: "Rocky",
      especie: "Perro",
      raza: "Golden mestizo",
      edadAproximada: 3,
      sexo: "Macho",
      tamano: "Grande",
      descripcion:
        "Tranquilo y muy noble. Ideal para familias con niños y casa con patio.",
      fotosUrls: [
        "https://images.unsplash.com/photo-1552053831-71594a27632d?auto=format&fit=crop&w=800&q=80",
      ],
      estadoAdopcion: "Disponible",
      activo: true,
      fechaRegistro: new Date(ahora.getTime() - 1000 * 60 * 60 * 12),
    },
    {
      id: "mas-mia",
      albergueId: "alb-cochabamba",
      nombre: "Mía",
      especie: "Gato",
      raza: "Atigrada",
      edadAproximada: 2,
      sexo: "Hembra",
      tamano: "Pequeño",
      descripcion:
        "Gatita independiente pero cariñosa. Esterilizada y con vacunas al día.",
      fotosUrls: [
        "https://images.unsplash.com/photo-1574158622682-e40e69881006?auto=format&fit=crop&w=800&q=80",
      ],
      estadoAdopcion: "Disponible",
      activo: true,
      fechaRegistro: new Date(ahora.getTime() - 1000 * 60 * 60 * 11),
    },
    {
      id: "mas-toto",
      albergueId: "alb-lapaz",
      nombre: "Toto",
      especie: "Perro",
      raza: "Bulldog francés mestizo",
      edadAproximada: 2,
      sexo: "Macho",
      tamano: "Pequeño",
      descripcion:
        "Pequeño y simpático, se adapta bien a departamento y al frío de La Paz.",
      fotosUrls: [
        "https://images.unsplash.com/photo-1583511655857-d19b40a7a54e?auto=format&fit=crop&w=800&q=80",
      ],
      estadoAdopcion: "Disponible",
      activo: true,
      fechaRegistro: new Date(ahora.getTime() - 1000 * 60 * 60 * 10),
    },
    {
      id: "mas-pelusa",
      albergueId: "alb-lapaz",
      nombre: "Pelusa",
      especie: "Gato",
      raza: "Pelo semilargo",
      edadAproximada: 1,
      sexo: "Hembra",
      tamano: "Pequeño",
      descripcion:
        "Muy juguetona y sociable con otros gatos. Le encanta trepar.",
      fotosUrls: [
        "https://images.unsplash.com/photo-1592194996308-7b43878e84a6?auto=format&fit=crop&w=800&q=80",
      ],
      estadoAdopcion: "Disponible",
      activo: true,
      fechaRegistro: new Date(ahora.getTime() - 1000 * 60 * 60 * 9),
    },
    {
      id: "mas-chispa",
      albergueId: "alb-santacruz",
      nombre: "Chispa",
      especie: "Perro",
      raza: "Terrier mestizo",
      edadAproximada: 4,
      sexo: "Hembra",
      tamano: "Mediano",
      descripcion:
        "Activa y muy inteligente. Necesita paseos diarios y aprende trucos rápido.",
      fotosUrls: [
        "https://images.unsplash.com/photo-1561037404-61cd46aa615b?auto=format&fit=crop&w=800&q=80",
      ],
      estadoAdopcion: "Disponible",
      activo: true,
      fechaRegistro: new Date(ahora.getTime() - 1000 * 60 * 60 * 8),
    },
    {
      id: "mas-negrito",
      albergueId: "alb-santacruz",
      nombre: "Negrito",
      especie: "Perro",
      raza: "Pug mestizo",
      edadAproximada: 5,
      sexo: "Macho",
      tamano: "Pequeño",
      descripcion:
        "Dormilón y muy apegado a las personas. Rescatado de la calle, ya recuperado.",
      fotosUrls: [
        "https://images.unsplash.com/photo-1517849845537-4d257902454a?auto=format&fit=crop&w=800&q=80",
      ],
      estadoAdopcion: "Disponible",
      activo: true,
      fechaRegistro: new Date(ahora.getTime() - 1000 * 60 * 60 * 7),
    },
  ];

  return { refugios, mascotas };
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  sembrarDemo()
    .then((resumen) => {
      console.log(`Emuladores sembrados para ${PROYECTO}.`);
      console.log(
        `Cuentas: ${Object.values(CUENTAS_DEMO)
          .map((c) => c.email)
          .join(", ")}`
      );
      console.log(
        `Refugios verificados: ${resumen.refugios} | Mascotas: ${resumen.mascotas}`
      );
    })
    .catch((error) => {
      console.error("Error al sembrar los emuladores:", error.message);
      process.exit(1);
    });
}
