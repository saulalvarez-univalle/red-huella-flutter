// Pruebas de integración de firestore.rules contra los emuladores locales
// (Auth 9099 y Firestore 8085) usando únicamente fetch nativo de Node.
//
// Uso con emuladores temporales:
//   JAVA_HOME="/Applications/Android Studio.app/Contents/jbr/Contents/Home" \
//     firebase emulators:exec --only auth,firestore --project demo-redhuella-flutter \
//     "node test/remote/reglas_firestore_test.mjs"

import {
  AUTH_URL,
  CLAVE_DEMO,
  CUENTAS_DEMO,
  FIRESTORE_URL,
  PROYECTO,
  crearCuentaAuth,
  escribirDocumento,
  sembrarDemo,
} from "../../tool/sembrar_demo.mjs";

const BASE_DOCS = `${FIRESTORE_URL}/v1/projects/${PROYECTO}/databases/(default)/documents`;

async function iniciarSesion(email, password = CLAVE_DEMO) {
  const resp = await fetch(
    `${AUTH_URL}/identitytoolkit.googleapis.com/v1/accounts:signInWithPassword?key=demo`,
    {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ email, password, returnSecureToken: true }),
    }
  );
  const data = await resp.json();
  if (!resp.ok) {
    throw new Error(`No se pudo autenticar ${email}: ${JSON.stringify(data)}`);
  }
  return { uid: data.localId, token: data.idToken };
}

function cabeceras(token) {
  const headers = { "Content-Type": "application/json" };
  if (token) {
    headers.Authorization = `Bearer ${token}`;
  }
  return headers;
}

async function getDoc(ruta, token) {
  return fetch(`${BASE_DOCS}/${ruta}`, {
    method: "GET",
    headers: cabeceras(token),
  });
}

async function listCollection(coleccion, token) {
  return fetch(`${BASE_DOCS}/${coleccion}`, {
    method: "GET",
    headers: cabeceras(token),
  });
}

async function createDoc(coleccion, fields, token, docId = null) {
  const query = docId ? `?documentId=${encodeURIComponent(docId)}` : "";
  return fetch(`${BASE_DOCS}/${coleccion}${query}`, {
    method: "POST",
    headers: cabeceras(token),
    body: JSON.stringify({ fields }),
  });
}

async function patchDoc(ruta, fields, maskFields, token) {
  const mask = maskFields
    .map((f) => `updateMask.fieldPaths=${encodeURIComponent(f)}`)
    .join("&");
  return fetch(`${BASE_DOCS}/${ruta}?${mask}`, {
    method: "PATCH",
    headers: cabeceras(token),
    body: JSON.stringify({ fields }),
  });
}

async function queryEquals(coleccion, campo, valor, token) {
  return fetch(`${BASE_DOCS}:runQuery`, {
    method: "POST",
    headers: cabeceras(token),
    body: JSON.stringify({
      structuredQuery: {
        from: [{ collectionId: coleccion }],
        where: {
          fieldFilter: {
            field: { fieldPath: campo },
            op: "EQUAL",
            value: { stringValue: valor },
          },
        },
      },
    }),
  });
}

const resultados = [];

async function caso(nombre, esperado, fn) {
  const resp = await fn();
  let obtenido;
  if (resp.ok) {
    obtenido = "permitido";
  } else if (resp.status === 403) {
    obtenido = "denegado";
  } else {
    obtenido = `http-${resp.status}: ${await resp.text()}`;
  }

  const ok = obtenido === esperado;
  resultados.push({ nombre, esperado, obtenido, ok });
  console.log(
    `${ok ? "  OK   " : "  FALLA"}  ${nombre} (esperado: ${esperado}, obtenido: ${obtenido})`
  );
}

async function main() {
  const { uids } = await sembrarDemo();

  // Escenarios adicionales de prueba preparados con permisos de emulador.
  const uidAdoptante2 = await crearCuentaAuth("adoptante2@redhuella.test");
  await escribirDocumento("users", uidAdoptante2, {
    uid: uidAdoptante2,
    nombreCompleto: "Segundo Adoptante (Demo)",
    email: "adoptante2@redhuella.test",
    rol: "Adoptante",
    estadoCuenta: "Activo",
  });

  const uidRefugioPendiente = await crearCuentaAuth(
    "refugio.pendiente@redhuella.test"
  );
  await escribirDocumento("users", uidRefugioPendiente, {
    uid: uidRefugioPendiente,
    nombreCompleto: "Refugio Pendiente (Demo)",
    email: "refugio.pendiente@redhuella.test",
    rol: "Albergue/Refugio",
    estadoCuenta: "Activo",
  });
  await escribirDocumento("albergues", "alb-pendiente", {
    userId: uidRefugioPendiente,
    nombreRefugio: "Refugio Sin Verificar",
    descripcion: "En revisión",
    direccion: "Calle Falsa 123",
    telefonoContacto: "70000099",
    departamentoId: "cochabamba",
    latitud: -17.39,
    longitud: -66.15,
    estadoVerificacion: "Pendiente_Verificacion",
    activo: true,
  });

  await escribirDocumento("mascotas", "mas-inactiva", {
    albergueId: "alb-cochabamba",
    nombre: "Toby",
    especie: "Perro",
    raza: "Mestizo",
    edadAproximada: 5,
    sexo: "Macho",
    tamano: "Mediano",
    descripcion: "Ya adoptado",
    fotosUrls: [],
    estadoAdopcion: "Adoptada",
    activo: true,
  });

  await escribirDocumento("solicitudes_adopcion", "sol-otro-adoptante", {
    adoptanteUserId: uidAdoptante2,
    mascotaId: "mas-milo",
    albergueId: "alb-cochabamba",
    mascotaNombre: "Milo",
    datosSolicitante: {
      nombre: "Segundo Adoptante",
      telefono: "71111111",
      tipoVivienda: "Casa",
      motivacion: "Solicitud sembrada para probar privacidad.",
    },
    estado: "Pendiente",
  });

  // Cuentas nuevas sin documento en `users` para probar creación desde cliente.
  const uidNuevoAdoptante = await crearCuentaAuth("nuevo@redhuella.test");
  const uidIntentoRefugio = await crearCuentaAuth("intento.refugio@redhuella.test");
  const uidIntentoAdmin = await crearCuentaAuth("intento.admin@redhuella.test");

  const adoptante = await iniciarSesion(CUENTAS_DEMO.adoptante.email);
  const refugio = await iniciarSesion(CUENTAS_DEMO.refugio.email);
  const refugioPendiente = await iniciarSesion("refugio.pendiente@redhuella.test");
  const nuevoAdoptante = await iniciarSesion("nuevo@redhuella.test");
  const intentoRefugio = await iniciarSesion("intento.refugio@redhuella.test");
  const intentoAdmin = await iniciarSesion("intento.admin@redhuella.test");

  console.log("\n1. Sin sesión (lectura y escritura bloqueadas)");
  await caso("visitante lista albergues", "denegado", () =>
    listCollection("albergues", null)
  );
  await caso("visitante lista mascotas", "denegado", () =>
    listCollection("mascotas", null)
  );
  await caso("visitante lee perfil ajeno", "denegado", () =>
    getDoc(`users/${uids.adoptante}`, null)
  );

  console.log("\n2. Colección users (solo rol Adoptante desde cliente)");
  await caso("nuevo usuario crea perfil Adoptante propio", "permitido", () =>
    createDoc(
      "users",
      {
        uid: { stringValue: uidNuevoAdoptante },
        nombreCompleto: { stringValue: "Nuevo Adoptante" },
        email: { stringValue: "nuevo@redhuella.test" },
        rol: { stringValue: "Adoptante" },
        estadoCuenta: { stringValue: "Activo" },
      },
      nuevoAdoptante.token,
      uidNuevoAdoptante
    )
  );
  await caso("cliente intenta registrarse como Albergue/Refugio", "denegado", () =>
    createDoc(
      "users",
      {
        uid: { stringValue: uidIntentoRefugio },
        nombreCompleto: { stringValue: "Falso Refugio" },
        email: { stringValue: "intento.refugio@redhuella.test" },
        rol: { stringValue: "Albergue/Refugio" },
        estadoCuenta: { stringValue: "Activo" },
      },
      intentoRefugio.token,
      uidIntentoRefugio
    )
  );
  await caso("cliente intenta registrarse como Admin", "denegado", () =>
    createDoc(
      "users",
      {
        uid: { stringValue: uidIntentoAdmin },
        nombreCompleto: { stringValue: "Falso Admin" },
        email: { stringValue: "intento.admin@redhuella.test" },
        rol: { stringValue: "Admin" },
        estadoCuenta: { stringValue: "Activo" },
      },
      intentoAdmin.token,
      uidIntentoAdmin
    )
  );
  await caso("adoptante lee su propio perfil", "permitido", () =>
    getDoc(`users/${adoptante.uid}`, adoptante.token)
  );
  await caso("adoptante lee perfil de otro usuario", "denegado", () =>
    getDoc(`users/${uids.refugio}`, adoptante.token)
  );
  await caso("adoptante intenta escalar su rol", "denegado", () =>
    patchDoc(
      `users/${adoptante.uid}`,
      { rol: { stringValue: "Albergue/Refugio" } },
      ["rol"],
      adoptante.token
    )
  );

  console.log("\n3. Lectura con sesión y publicación de mascotas");
  await caso("adoptante autenticado lista albergues", "permitido", () =>
    listCollection("albergues", adoptante.token)
  );
  await caso("adoptante autenticado lista mascotas", "permitido", () =>
    listCollection("mascotas", adoptante.token)
  );
  await caso("adoptante intenta publicar una mascota", "denegado", () =>
    createDoc(
      "mascotas",
      {
        albergueId: { stringValue: "alb-cochabamba" },
        nombre: { stringValue: "Intento" },
        estadoAdopcion: { stringValue: "Disponible" },
        activo: { booleanValue: true },
      },
      adoptante.token
    )
  );
  await caso(
    "dueño de refugio Verificado publica mascota en su refugio",
    "permitido",
    () =>
      createDoc(
        "mascotas",
        {
          albergueId: { stringValue: "alb-cochabamba" },
          nombre: { stringValue: "Sol" },
          especie: { stringValue: "Perro" },
          raza: { stringValue: "Mestizo" },
          edadAproximada: { integerValue: "1" },
          sexo: { stringValue: "Hembra" },
          tamano: { stringValue: "Pequeño" },
          descripcion: { stringValue: "Cachorra publicada en prueba de reglas." },
          fotosUrls: { arrayValue: { values: [] } },
          estadoAdopcion: { stringValue: "Disponible" },
          activo: { booleanValue: true },
        },
        refugio.token
      )
  );
  await caso(
    "dueño de refugio Verificado intenta publicar en refugio ajeno",
    "denegado",
    () =>
      createDoc(
        "mascotas",
        {
          albergueId: { stringValue: "alb-lapaz" },
          nombre: { stringValue: "Ajena" },
          estadoAdopcion: { stringValue: "Disponible" },
          activo: { booleanValue: true },
        },
        refugio.token
      )
  );
  await caso(
    "dueño de refugio Pendiente intenta publicar mascota",
    "denegado",
    () =>
      createDoc(
        "mascotas",
        {
          albergueId: { stringValue: "alb-pendiente" },
          nombre: { stringValue: "SinVerificar" },
          estadoAdopcion: { stringValue: "Disponible" },
          activo: { booleanValue: true },
        },
        refugioPendiente.token
      )
  );

  console.log("\n4. Solicitudes de adopción (integridad y privacidad)");
  await caso(
    "adoptante crea solicitud Pendiente válida con albergueId correcto",
    "permitido",
    () =>
      createDoc(
        "solicitudes_adopcion",
        {
          adoptanteUserId: { stringValue: adoptante.uid },
          mascotaId: { stringValue: "mas-luna" },
          albergueId: { stringValue: "alb-cochabamba" },
          mascotaNombre: { stringValue: "Luna" },
          datosSolicitante: {
            mapValue: {
              fields: {
                nombre: { stringValue: "Camila Rojas" },
                telefono: { stringValue: "70712345" },
                tipoVivienda: { stringValue: "Casa" },
                motivacion: {
                  stringValue:
                    "Tenemos espacio seguro y experiencia con perros adoptados.",
                },
              },
            },
          },
          estado: { stringValue: "Pendiente" },
        },
        adoptante.token
      )
  );
  await caso("adoptante intenta crear solicitud ya Aprobada", "denegado", () =>
    createDoc(
      "solicitudes_adopcion",
      {
        adoptanteUserId: { stringValue: adoptante.uid },
        mascotaId: { stringValue: "mas-luna" },
        albergueId: { stringValue: "alb-cochabamba" },
        estado: { stringValue: "Aprobada" },
      },
      adoptante.token
    )
  );
  await caso(
    "adoptante intenta crear solicitud con albergueId que no es de la mascota",
    "denegado",
    () =>
      createDoc(
        "solicitudes_adopcion",
        {
          adoptanteUserId: { stringValue: adoptante.uid },
          mascotaId: { stringValue: "mas-luna" },
          albergueId: { stringValue: "alb-lapaz" },
          estado: { stringValue: "Pendiente" },
        },
        adoptante.token
      )
  );
  await caso(
    "adoptante intenta crear solicitud a nombre de otro usuario",
    "denegado",
    () =>
      createDoc(
        "solicitudes_adopcion",
        {
          adoptanteUserId: { stringValue: uidAdoptante2 },
          mascotaId: { stringValue: "mas-luna" },
          albergueId: { stringValue: "alb-cochabamba" },
          estado: { stringValue: "Pendiente" },
        },
        adoptante.token
      )
  );
  await caso(
    "adoptante intenta solicitar una mascota ya Adoptada",
    "denegado",
    () =>
      createDoc(
        "solicitudes_adopcion",
        {
          adoptanteUserId: { stringValue: adoptante.uid },
          mascotaId: { stringValue: "mas-inactiva" },
          albergueId: { stringValue: "alb-cochabamba" },
          estado: { stringValue: "Pendiente" },
        },
        adoptante.token
      )
  );
  await caso("adoptante lista sus propias solicitudes", "permitido", () =>
    queryEquals(
      "solicitudes_adopcion",
      "adoptanteUserId",
      adoptante.uid,
      adoptante.token
    )
  );
  await caso(
    "adoptante intenta listar todas las solicitudes sin filtro",
    "denegado",
    () => listCollection("solicitudes_adopcion", adoptante.token)
  );
  await caso(
    "adoptante intenta consultar las solicitudes de otro adoptante",
    "denegado",
    () =>
      queryEquals(
        "solicitudes_adopcion",
        "adoptanteUserId",
        uidAdoptante2,
        adoptante.token
      )
  );
  await caso(
    "adoptante intenta leer por ID una solicitud ajena",
    "denegado",
    () => getDoc("solicitudes_adopcion/sol-otro-adoptante", adoptante.token)
  );

  const fallidas = resultados.filter((r) => !r.ok);
  console.log(
    `\nResumen: ${resultados.length - fallidas.length}/${resultados.length} pruebas de reglas aprobadas.`
  );
  if (fallidas.length > 0) {
    process.exit(1);
  }
}

main().catch((error) => {
  console.error("Error ejecutando pruebas de reglas:", error);
  process.exit(1);
});
