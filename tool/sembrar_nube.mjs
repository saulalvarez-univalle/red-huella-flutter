// Carga los mismos datos sintéticos de demostración en el proyecto real de
// Firebase (red-huella-flutter). Es idempotente: si las cuentas ya existen,
// reutiliza sus UID y sobrescribe los documentos con los mismos IDs.
//
// No guarda ningún secreto:
// - La contraseña de las cuentas de demostración se pasa por la variable
//   CLAVE_DEMO_NUBE (se guarda fuera del repositorio).
// - Las escrituras en Firestore usan el token OAuth de la sesión de
//   firebase-tools del propietario del proyecto (no hay cuenta de servicio
//   ni llave privada). Ese acceso de propietario es lo que permite crear los
//   refugios ya verificados, que las reglas no dejan crear desde la app.
//
// Uso (después de cualquier comando de firebase-tools, para que el token
// esté vigente):
//   FIREBASE_PROJECT_ID=red-huella-flutter FIREBASE_API_KEY=... \
//   CLAVE_DEMO_NUBE=... node tool/sembrar_nube.mjs

import { readFileSync } from "node:fs";
import { homedir } from "node:os";
import { join } from "node:path";
import {
  CUENTAS_DEMO,
  aCamposFirestore,
  catalogoDemo,
  perfilDemo,
} from "./sembrar_demo.mjs";

const PROYECTO = process.env.FIREBASE_PROJECT_ID;
const API_KEY = process.env.FIREBASE_API_KEY;
const CLAVE = process.env.CLAVE_DEMO_NUBE;

function exigir(valor, nombre) {
  if (!valor) {
    console.error(`Falta la variable ${nombre}.`);
    process.exit(1);
  }
}

function tokenPropietario() {
  if (process.env.GOOGLE_OAUTH_TOKEN) return process.env.GOOGLE_OAUTH_TOKEN;
  const ruta = join(homedir(), ".config/configstore/firebase-tools.json");
  const { tokens } = JSON.parse(readFileSync(ruta, "utf8"));
  if (!tokens?.access_token || tokens.expires_at < Date.now() + 60_000) {
    throw new Error(
      "El token de firebase-tools venció: ejecuta cualquier comando de " +
        "firebase-tools (por ejemplo `firebase projects:list`) y repite."
    );
  }
  return tokens.access_token;
}

async function cuentaAuth(email) {
  const base = "https://identitytoolkit.googleapis.com/v1/accounts";
  const cuerpo = JSON.stringify({ email, password: CLAVE, returnSecureToken: true });
  const opciones = { method: "POST", headers: { "Content-Type": "application/json" }, body: cuerpo };

  let resp = await fetch(`${base}:signUp?key=${API_KEY}`, opciones);
  let datos = await resp.json();
  if (!resp.ok && datos.error?.message === "EMAIL_EXISTS") {
    resp = await fetch(`${base}:signInWithPassword?key=${API_KEY}`, opciones);
    datos = await resp.json();
  }
  if (!resp.ok) {
    throw new Error(`No se pudo preparar ${email}: ${datos.error?.message}`);
  }
  return datos.localId;
}

async function escribir(token, coleccion, id, datos) {
  const url =
    `https://firestore.googleapis.com/v1/projects/${PROYECTO}` +
    `/databases/(default)/documents/${coleccion}/${id}`;
  const resp = await fetch(url, {
    method: "PATCH",
    headers: { "Content-Type": "application/json", Authorization: `Bearer ${token}` },
    body: JSON.stringify({ fields: aCamposFirestore(datos) }),
  });
  if (!resp.ok) {
    throw new Error(`No se pudo escribir ${coleccion}/${id}: ${await resp.text()}`);
  }
}

async function main() {
  exigir(PROYECTO, "FIREBASE_PROJECT_ID");
  exigir(API_KEY, "FIREBASE_API_KEY");
  exigir(CLAVE, "CLAVE_DEMO_NUBE");
  if (PROYECTO.startsWith("demo-")) {
    throw new Error("Para los emuladores usa tool/sembrar_demo.mjs.");
  }

  const token = tokenPropietario();
  const ahora = new Date();
  const uids = {};

  for (const [alias, cuenta] of Object.entries(CUENTAS_DEMO)) {
    uids[alias] = await cuentaAuth(cuenta.email);
    await escribir(token, "users", uids[alias], perfilDemo(uids[alias], cuenta, ahora));
  }

  const { refugios, mascotas } = catalogoDemo(uids, ahora);
  for (const { id, ...datos } of refugios) await escribir(token, "albergues", id, datos);
  for (const { id, ...datos } of mascotas) await escribir(token, "mascotas", id, datos);

  console.log(`Proyecto ${PROYECTO} sembrado.`);
  console.log(`Cuentas: ${Object.values(CUENTAS_DEMO).map((c) => c.email).join(", ")}`);
  console.log(`Refugios verificados: ${refugios.length} | Mascotas: ${mascotas.length}`);
}

main().catch((error) => {
  console.error("Error al sembrar el proyecto:", error.message);
  process.exit(1);
});
