# Historia #3: cerrar sesión (temporal; se descarta al pasar a la siguiente historia)

Estado: **aprobada.**

## Historia
Como usuario final, quiero cerrar mi sesión con una confirmación previa, para que nadie use mi cuenta en este teléfono. (RF-08) Requiere: #1

## Criterios de aceptación
- [ ] Dado que estoy en Perfil, cuando toco "Cerrar sesión", entonces veo "¿Seguro que quieres cerrar sesión?" con "Cancelar" y "Cerrar sesión"; si cancelo, sigo en Perfil con mi sesión abierta.
- [ ] Dado que veo la confirmación y hay conexión, cuando toco "Cerrar sesión", entonces veo el inicio de sesión, al reabrir la app me vuelve a pedir la contraseña y mi sesión anterior ya no es válida en el servidor.
- [ ] Dado que no hay red o el servidor falla, cuando confirmo "Cerrar sesión", entonces veo el inicio de sesión igualmente y al reabrir la app me pide la contraseña.

## Plan
- Barra inferior con "Mis eventos" y "Perfil"; Perfil lleva solo el botón "Cerrar sesión" con el estilo del diseño y el cuadro de confirmación.
- Estado: al confirmar, muestra carga en el botón (sin doble toque), cierra la sesión y lleva al inicio de sesión.
- Datos: pide al servidor invalidar la sesión y borra los tokens del teléfono, responda lo que responda.
- API: cierre de sesión.
- Navegación: cambiar de pestaña conserva el saludo con el nombre, y tras salir el botón "atrás" no regresa a las pantallas con sesión.

## Fuera de alcance
- El resto de Perfil: encabezado, tarjeta de cuenta, lista de opciones, teléfono y contraseña (#19, #20, #21).
- La pestaña QR (#14) y la barra superior con campana (#16).
- Reintentar más tarde la invalidación que no llegó al servidor.
- Cerrar las sesiones de otros dispositivos.

## Dependencias del backend
Leído en el código de `ecuishare-web3`; **no se ha llamado a ningún endpoint**.
- `POST /auth/logout`: existe. Responde 204 e invalida el par completo (acceso y refresco). Acepta cualquiera de los dos como Bearer; la app enviará el de refresco, porque el de acceso vence a los 15 minutos.
- No hace falta cambiar el backend.

## Sugerencias (tú decides)
- Anotar en `docs/012-CAMBIOS-QUE-CHOCAN-CON-LA-ERS.md` que, sin red, la app cierra sesión sin invalidar el token en el servidor (RF-08): el token sigue vivo hasta vencer.
