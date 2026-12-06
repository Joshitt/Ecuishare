# Contrato API móvil: lo que la app espera del backend

Base: `/api/v1`. Autenticación: `Authorization: Bearer <token>`.
Errores: `{"error":{"codigo","mensaje","detalles"}}` (la app ya lo lee) o validaciones de Laravel (`errors`).
Idempotencia: operaciones de escritura con `Idempotency-Key` (8 a 100 caracteres `A-Za-z0-9:_-`).

> **Nota para 00Ecuishare_app:** este contrato se escribió con la app anterior (`ecuishare_app`).
> En la app nueva todavía no hay ningún endpoint implementado: lee "la app lo usa" como "la app lo usará".
> Revisión del 05/12/2026 en `routes/api.php` del backend: ya existen `GET auth/perfil` y `PUT auth/perfil`,
> que cubren en parte el punto 1 (`/me`). Confírmalo con el equipo web antes de implementar el perfil.

Lo marcado ✅ existe en el backend. Lo marcado ❌ devuelve 404 hoy: la app debe detectarlo, mostrar
"no disponible" y no romperse, para que empiece a funcionar sin cambios cuando el endpoint exista.

## ✅ Ya existe y la app lo usa

| Endpoint | Uso en la app | Requerimiento |
|---|---|---|
| `POST /auth/login`, `refresh`, `logout` | Sesión y token de refresco cifrado | RF-02, RF-03, RF-08, RF-09 |
| `GET /articulos?desde&hasta&area&categoria&q&per_page&page` | Catálogo, filtros, selección | RF-38 |
| `GET /solicitudes`, `GET /solicitudes/{id}` | Mis eventos, detalle, partes por área | RF-43, RF-39 |
| `POST /solicitudes` | Crear evento (renglones por categoría o por unidad) | RF-37, RF-59 |
| `POST /solicitudes/{id}/cancelaciones` | Cancelación total o parcial con motivo | RF-84 |
| `POST /qr/validar`, `POST /qr/aceptar` | Entrega y devolución | RF-13, RF-14, RF-15, RF-19 |

## ❌ Falta en el backend (ordenado por prioridad)

### 1. Perfil: `GET /me`, `PATCH /me` (RF-07)
```json
GET /me  ->  {"data":{"nombre":"...","area":"...","email":"...","nivel":2,"telefono":"...","rol":"usuario_final"}}
PATCH /me  {"telefono":"..."}   // solo ese campo; ignorar/rechazar nivel y area
```
Hoy la app solo muestra el correo y el rol que guardó al iniciar sesión.

### 2. Registro y recuperación (RF-56, RF-05), sin sesión
```
POST /auth/register          {"nombre","email","password"}  -> 201 (cuenta inactiva + correo de verificación)
POST /auth/password/forgot   {"email"}                      -> 200 siempre (no revelar si existe)
```
Rechazar el registro si el correo no cumple un patrón autorizado (RN-04). El enlace de restablecimiento
expira a los 15 min, es de un solo uso e invalida sesiones (RF-05).

### 3. Notificaciones (RF-82, RF-83, RF-42, RF-72, RF-95, RF-96, RF-97)

**Actualización (VPS):** `GET /notificaciones` (paginado), `PATCH /notificaciones/{id}/leer` y
`PATCH /notificaciones/leer-todas` ya existen en el VPS y la app los usa. Campos: `notificacion_id`, `tipo`,
`titulo`, `mensaje`, `solicitud_id`, `fecha_creacion`, `fecha_lectura`. `POST /dispositivos` existe y pide
`token_push` y `plataforma`; falta integrar Firebase en la app para enviarlos.
Lo que sigue describe la propuesta original:

```
GET  /notificaciones                -> {"data":[{"id","titulo","texto","fecha","leida":false,"solicitud_id":7}]}
POST /notificaciones/{id}/leer
POST /notificaciones/leer-todas
POST /dispositivos {"token_push","plataforma"}   // registro FCM/APNs para push
```
Mientras no exista, la app **deriva** avisos de las solicitudes (aprobada, rechazada, expirada,
recordatorios 48 h / 24 h, devolución próxima y vencida). Son avisos dentro de la app, **no push**:
los recordatorios con la app cerrada requieren FCM del lado del servidor.

### 4. Decisión ante unidades liberadas (RF-47, RF-93)
```
POST /solicitudes/{id}/decision {"opcion":"sustituto"|"continuar"}
```
"Cancelar el evento" ya usa `/cancelaciones`. Para el sustituto se necesitará además proponer y aceptar:
`GET /solicitudes/{id}/sustitutos` y `POST /solicitudes/{id}/sustitutos/{n}/aceptar`.
Si el usuario no responde antes del inicio del evento, el servidor mantiene lo restante.

### 5. Mensajería del evento (RF-49)
```
GET  /solicitudes/{id}/mensajes -> {"data":[{"id","autor","texto","fecha","mio":true}]}
POST /solicitudes/{id}/mensajes {"texto"}     // 403 si el préstamo está cerrado (solo lectura)
```

### 6. Archivo iCalendar del servidor (RF-41)
`GET /solicitudes/{id}/calendario.ics` hoy responde 503. La app **genera el `.ics` localmente**
(recogida→devolución, lugar, equipo, responsable), por lo que no depende de este endpoint.

## Ajustes a lo que ya existe

- **RF-04:** el login con dominio desconocido responde `DOMINIO_NO_REGISTRADO` ("Tu correo no pertenece a una
  institución registrada"). Eso revela información. Debe ser el mismo mensaje que para contraseña errónea.
  La app ya oculta el detalle y muestra siempre "Correo o contraseña incorrectos.", pero el servidor debe corregirlo.
- **RF-67 (cobertura parcial):** `POST /solicitudes` rechaza con `SIN_DISPONIBILIDAD` si la cantidad excede lo libre.
  La app calcula la cobertura con el catálogo y envía solo lo cubierto, pero el faltante no queda registrado.
  Propuesta: aceptar `renglones[].cantidad_solicitada` (opcional) y guardar la diferencia como faltante;
  `SolicitudResource` ya expone `cantidad_solicitada` y `cantidad_cubierta`.
- **RF-47:** el motivo de liberación es `cancelacion` tanto si cancela el solicitante como si cancela el encargado.
  La app distingue las cancelaciones propias de forma local. Convendría un motivo separado
  (p. ej. `cancelacion_solicitante` / `cancelacion_encargado`) o el campo `cancelado_por`.
- **RF-64:** para el desplazamiento jerárquico, el catálogo debería devolver `disponibilidad: "desplazable"`
  (ocupado por un nivel inferior, sin revelar quién). La app ya lo muestra como "Por prioridad".
- **RF-13/RF-19:** `POST /qr/validar` devuelve `articulos[]` con `nombre`, `cantidad` y `motivo`. La app trata como
  excluido todo artículo con `motivo` no vacío o `cantidad` 0. Para la devolución se espera además `condicion`.
  Conviene incluir `area_id` en la respuesta: hoy la app lo deduce buscando `parte_id` entre las solicitudes.
- **Nombres:** `partes[].ocupaciones[]` solo trae `articulo_id` y `partes[]` solo `area_id`. La app los rotula
  con el catálogo; sería más robusto incluir `articulo` y `area` (nombre) en la respuesta.
- **RF-09:** el token de acceso dura 15 min y el de refresco 30 días. Correcto; no hay nada que cambiar.

## Pendiente de la app (no depende del backend)

- iOS: agregar `NSCameraUsageDescription` al `Info.plist` (el permiso de cámara solo está en Android).
- Push real (FCM/APNs) cuando el servidor registre dispositivos (punto 3).
- Cambiar `usesCleartextTraffic` y usar HTTPS antes de producción (RNF-03).
- Fotografías de artículos: el catálogo no trae imagen; la app muestra un ícono.
