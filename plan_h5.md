# Historia #5: restablecer contraseña (temporal; se elimina al aprobarla en /pareja)

Estado: **aprobada**, con la sugerencia incluida.

## Historia
Como usuario final, quiero restablecer mi contraseña desde el inicio de sesión, para recuperar el acceso si la olvido. (RF-01.3, RF-05)

## Criterios de aceptación
- [ ] Dado que estoy en el inicio de sesión, cuando toco "¿Olvidaste tu contraseña?", escribo un correo válido y toco "Enviar enlace", entonces veo "Si existe una cuenta activa y verificada con ese correo, recibirás un enlace para restablecer tu contraseña." con un botón "Iniciar sesión" (el mismo aviso exista o no la cuenta), y si existe me llega el correo.
- [ ] Dado que recibí el enlace hace menos de 15 minutos, cuando lo abro y guardo una contraseña nueva de al menos 8 caracteres con una letra y un número, entonces puedo entrar a la app con ella y las sesiones que tenía abiertas dejan de funcionar.
- [ ] Dado un enlace con más de 15 minutos o ya usado, cuando intento guardar una contraseña con él, entonces se me avisa que el enlace no sirve y mi contraseña no cambia.

## Plan
- El inicio de sesión gana el enlace "¿Olvidaste tu contraseña?", que abre "Restablecer contraseña": un campo de correo y el botón "Enviar enlace", deshabilitado hasta que el correo sea válido.
- Estado: bloquea mientras envía; distingue éxito, demasiados intentos y falta de red.
- Datos y API: piden el enlace.
- Pantalla de aviso tras enviar. La contraseña nueva se escribe en el formulario web que abre el correo.
- Backend (repositorio web, en su propia rama): endpoint para pedir el enlace, vigencia de 15 minutos y contraseña con letra y número.

## Decisiones (06/12/2026)
- Las reglas nuevas valen **solo para enlaces pedidos desde la app**: 15 minutos, contraseña de 8 a 20 con letra y número, y aviso en español si el enlace venció.
- La recuperación web que ya existe (incluido el Encargado de Área) **no se toca**: 60 minutos y su regla actual. Choca con RF-05; anotarlo en 012.
- Endpoint: `POST /auth/password/forgot`, 200 exista o no la cuenta. Con 404/503 la app dice "Esta función no está disponible por ahora."

## Fuera de alcance
- Escribir la contraseña nueva dentro de la app, o que el enlace abra la app.
- Cambiar la contraseña desde el perfil (#20).
- Recuperación para cuentas pendientes o sin verificar: el backend no les envía enlace.

## Dependencias del backend
Leído en el código de `ecuishare-web3`; no se ha llamado a ningún endpoint.
- **Falta (bloquea):** endpoint de la API para pedir el enlace. La lógica ya existe y la usa la web.
- **Cambiar (solo enlaces de la app):** vigencia de 15 minutos y contraseña de 8 a 20 con letra y número.
- Ya cumple: enlace de un solo uso y cierre de las sesiones de la app.
- Por confirmar: si también se cierran las sesiones abiertas en la web (RF-05.4).
- Para probar en local: el enlace apunta a `127.0.0.1:8086`; ábrelo en la PC o en el teléfono con `adb reverse`.

## Orden de trabajo (era sugerencia)
- Programar **después de la #4**, para reutilizar su pantalla de aviso y su validación de correo.
