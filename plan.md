# Historia #1: iniciar sesión (temporal; se descarta al pasar a la siguiente historia)

## Historia
Como usuario final, quiero iniciar sesión con mi correo y contraseña y ver "Mis eventos" con mi nombre, para empezar a usar la app. (RF-01, RF-02, RF-03, RF-04, RF-06)

## Criterios de aceptación
- [ ] Dado que estoy en el inicio de sesión con un correo de formato válido y una contraseña escrita, cuando toco "Iniciar sesión" con credenciales correctas, entonces veo "Mis eventos" con el saludo "¡HOLA, <MI NOMBRE>!".
- [ ] Dado que estoy en el inicio de sesión, cuando el correo no existe, su dominio no está registrado o la contraseña no coincide, entonces veo en todos los casos el mismo mensaje "Correo o contraseña incorrectos" y no se me dice cuál falló.
- [ ] Dado que fallé varias veces seguidas, cuando intento de nuevo, entonces veo "Demasiados intentos. Inténtalo de nuevo en un momento." y no puedo enviar el formulario por unos segundos.

## Plan
- Pantalla de inicio de sesión (sin chip de institución) con correo, contraseña con ojo, botón deshabilitado hasta que el correo sea válido y la contraseña no esté vacía, e indicador de carga que bloquea los campos.
- Estado: maneja envío, carga, mensaje genérico de error y bloqueo temporal cuando el servidor responde 429. Al tener éxito, navega a Mis eventos.
- Datos: el repositorio de autenticación hace el login, guarda los tokens en almacenamiento cifrado y pide el perfil para obtener el nombre. Devuelve un modelo de sesión con el nombre.
- API: llamadas a login y perfil. Los errores de credenciales y de dominio se reducen al mismo resultado "credenciales incorrectas"; el 429 se trata aparte.
- Mis eventos en estado vacío con el saludo. La lista real queda para #6.

## Fuera de alcance
- Código de institución y chip "Cambiar" (#22).
- Mantener la sesión al reabrir la app y renovar el token (#2). Aquí los tokens solo se guardan.
- Cerrar sesión (#3), crear cuenta (#4), restablecer contraseña (#5). Los enlaces se muestran, pero no hacen nada.
- Lista de eventos, botón "+" y campana funcional.

## Dependencias del backend
Revisado solo leyendo el código de `ecuishare-web3`; **no se ha llamado a ningún endpoint**. Confirmar con `curl` antes de fijar las pruebas de conversión de JSON.
- `POST /auth/login` `{email, password}`: por confirmar. Según el código devuelve `access_token`, `refresh_token`, `token_type`, `access_expires_at`, `refresh_expires_at` y `usuario {id, rol, institucion_id}`. No trae el nombre.
- `GET /auth/perfil`: por confirmar. Según el código responde `{"usuario": {nombre, apellidos, email, telefono, nivel, ...}}`.
- Por confirmar: que una cuenta pendiente de nivel falle con 401 (igual que una contraseña errónea).
- Por confirmar: forma del 429 y si trae `Retry-After`. Límite según el código: 5 intentos por minuto, por correo y por IP.
- Dominio desconocido: el servidor responde 404 `DOMINIO_NO_REGISTRADO` con mensaje propio. La app lo enmascara. Mejora opcional del backend: unificarlo con el 401 (RF-04.2).
- Mejora opcional del backend: alinear el bloqueo con RF-04.3 (5 intentos, 15 min).

## Sugerencias (tú decides)
- Contar los 429 del servidor para el bloqueo, en lugar de un contador propio en la app.
- Si el 429 trae `Retry-After`, usarlo como duración del bloqueo, para no fijar un tiempo en la app.
- Primer paso de `/pareja`: fijar con `curl` las respuestas reales de login, perfil, 401 y 429.
