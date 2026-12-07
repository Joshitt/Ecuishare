# Cambios definidos que chocan con la ERS (pendientes de corregir)

Fecha: 06/12/2026. Origen: historia #1 «iniciar sesión» (RF-01 a RF-04, RF-06), sesión `/pareja`.
Este documento **solo anota**: nada de lo de aquí se ha corregido en la ERS ni, salvo lo indicado, en el backend.
Documento de referencia: `docs/Requerimientos funcionales_Solamente.txt` (y la ERS v2.0).

Estado: `Pendiente` = hay que decidir o corregir; `Hecho` = ya aplicado.

## 1. Choques con requerimientos

| # | La ERS dice | Lo que se definió / lo que hace hoy el sistema | Qué hay que corregir | Estado |
|---|---|---|---|---|
| 1 | **RF-56.4 y RN-18:** el nivel y el tipo de usuario se derivan automáticamente del patrón del correo. Solo el Administrador de Institución puede **modificarlo**, con un motivo. | El nivel **no** se asigna por patrón: lo asigna el **Administrador de Institución** al activar la cuenta, tras recibir una notificación del registro (ya está en el `CLAUDE.md`). La cuenta nueva queda pendiente hasta entonces. | Reescribir RF-56.4 y RN-18 en la ERS. RF-56.3 debe distinguir «verificar el correo» de «ser activada por el administrador». | Pendiente |
| 2 | **RF-04.3:** tras 5 intentos fallidos se bloquea el acceso **15 minutos**. | El backend limita a **5 intentos por minuto**, por correo y por IP (HTTP 429 con `Retry-After`). La app bloquea el botón durante lo que diga `Retry-After`; si falta, **60 s**. | Decidir: subir el bloqueo del backend a 15 min (`AppServiceProvider.php`, limitador `login`) o cambiar RF-04.3 en la ERS. Si el backend cambia, la app sigue funcionando sin cambios. | Pendiente |
| 3 | **RF-04.1 y RF-04.2:** el mensaje es idéntico para correo inexistente y contraseña errónea, y no revela si el correo existe. | Para un dominio no registrado el backend responde **404 `DOMINIO_NO_REGISTRADO`** con un mensaje propio, lo que revela qué dominios existen. La app lo **enmascara** con el mismo «Correo o contraseña incorrectos». | Unificar en el backend el 404 con el 401. Mientras tanto, la protección está solo en la app. | Pendiente |
| 4 | **RF-04:** el mensaje genérico sin excepciones. | Con la **contraseña correcta** pero la cuenta no lista, el backend responde **403** `CORREO_NO_VERIFICADO` o `CUENTA_EN_REVISION` y la app muestra el mensaje del servidor. No revela cuentas a quien no tenga la contraseña. | Añadir esta excepción a RF-04 (y a RF-56) en la ERS; está en el backend como SC-003 (ALE-06) pero no en la ERS. | Pendiente |
| 5 | **RF-06.3:** en la app móvil, el Encargado de Área accede a las funciones de solicitante (RF-37). | La app es **solo para el usuario final**. No se probó qué pasa si un Encargado de Área inicia sesión en ella: la app hoy no valida el rol. | Decidir si el Encargado de Área usará la app. Si no, corregir RF-06.3. Si sí, añadir la historia. | Pendiente |
| 6 | **RF-01.3:** la pantalla ofrece acceso a la recuperación de contraseña. | Los enlaces «Crear cuenta» (#4) y «¿Olvidaste tu contraseña?» (#5) **ya existen**. El código de institución (chip «Cambiar») llega en la #22. | Nada en la ERS. | Hecho |
| 7 | **RF-08:** al cerrar sesión se invalida el *token* en el servidor; un uso posterior responde 401. | Definido en la historia #3: **sin red o con el servidor caído** la app cierra la sesión y borra los tokens del teléfono, pero el servidor **no se entera** y el *token* de refresco sigue vigente hasta vencer (30 días). No se reintenta después. | Añadir esta excepción a RF-08 en la ERS, o crear una historia que reintente la invalidación. | Pendiente |
| 8 | **RF-56.1:** el registro solicita nombre completo, correo y contraseña. | Definido en la historia #4: el registro pide **nombre y apellidos por separado**, correo, contraseña con confirmación y **teléfono opcional**, además de la casilla de términos (todavía sin documentos ni enlaces). | Actualizar RF-56.1 y el diseño de `Movil.txt`, que tiene un solo campo «Nombre completo». | Pendiente |
| 9 | **RF-05.1 y RF-05.3:** el enlace para restablecer la contraseña expira a los **15 minutos** y la contraseña nueva cumple la política de complejidad. | Definido en la historia #5: se cumple **solo en los enlaces pedidos desde la app** (15 minutos; de 8 a 20 caracteres con letra y número). La recuperación **web** que ya existía no se tocó: **60 minutos** y mínimo 8 caracteres (máximo 72), sin exigir letra ni número. | Decidir si la web (incluido el Encargado de Área) adopta las reglas de RF-05 o se añade la excepción a la ERS. | Pendiente |

## 2. Backend que contradice la regla del punto 1

| Dónde | Qué pasa | Qué hacer | Estado |
|---|---|---|---|
| `app/Services/Registro/EstadoAccesoCuenta.php:91` | El mensaje de `CUENTA_EN_REVISION` decía «tu encargado de área debe asignarte tu nivel». | Ahora dice «el administrador de tu institución debe asignarte tu nivel». Falta commitear en `ecuishare-web3`. | Hecho (sin commit) |
| `routes/panel/area.php:70-71` y `CuentasPorActivarController` | El **Encargado de Área** también puede asignar nivel y activar cuentas de los usuarios de su área (`/area/cuentas-por-activar`). | Si solo debe hacerlo el Administrador de Institución, quitar esa ruta y su pantalla. | Pendiente |
| `app/Http/Controllers/Web/Registro/CuentaController.php:8` y `tests/Feature/ModeloTres/AltaAccesoModeloTresTest.php:152` | Los comentarios dicen que el Encargado de Área pone la contraseña o activa la cuenta. | Revisar y actualizar los comentarios y las pruebas según lo que se decida arriba. | Pendiente |
| Registro del usuario final (historia #4) | El área era obligatoria y los textos nombraban al encargado de área. | Área opcional, contraseña con letra y número, y textos que nombran al administrador de la institución (correo, aviso, respuesta, mensaje de cuenta en revisión y página de verificación). Falta commitear en `ecuishare-web3`. | Hecho (sin commit) |

## 3. Decisiones de la app sin choque directo, pero no documentadas en la ERS

- **Contraseña al registrarse:** la app admite de 8 a **20** caracteres, con letra y número. El servidor admite hasta 72, y el inicio de sesión no pone límite.
- **Saludo:** «¡HOLA, <NOMBRE>!» en mayúsculas, solo con el `nombre` del perfil (sin apellidos).
- **Correo válido:** formato `algo@dominio.ext`; la validación real es del servidor.
- **Error de conexión:** un solo mensaje, «No se pudo conectar. Revisa tu conexión e inténtalo de nuevo», para cualquier fallo que no sea de credenciales, cuenta pendiente o límite de intentos.
- **Sesión:** esta historia solo guarda los tokens en el almacenamiento cifrado (RF-09). Mantener la sesión al reabrir y renovar el token es la historia #2; por ahora el nombre viaja con la navegación.

## 4. Hallazgos del backend que no estaban en ningún documento

El contrato `003-CONTRATO-API-MOVIL.md` se eliminó del repositorio; esto se verificó con `curl` contra el backend local:

- `POST /auth/login` envuelve la respuesta en `data` (`{"data": {"access_token", "refresh_token", ...}}`) y no trae el nombre.
- `GET /auth/perfil` responde `{"usuario": {nombre, apellidos, email, telefono, nivel, ...}}`.
- El 401 de credenciales usa el formato `{"error": {"codigo": "NO_AUTENTICADO", ...}}`; el 429 usa `{"message": "..."}` y el 401 sin token del perfil `{"message": ""}`. La app decide solo por el código HTTP.
- El límite de 5 intentos es **compartido por IP**: intentos con correos distintos desde la misma IP suman.

## 5. Cancelar un evento (historia #12, 07/12/2026)

- El servidor rechaza **toda** cancelación si ya pasó la hora de recogida o si ya se entregó alguna unidad. RF-84.3
  permitiría cancelar lo no entregado. Por ahora se deja así y la app oculta las opciones en esos casos.
