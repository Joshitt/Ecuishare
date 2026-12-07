# Historia #6a: lista de mis eventos (temporal; se elimina al aprobarla en /pareja)

Estado: **aprobada**, con las sugerencias incluidas.

## División de la historia #6 (para el tablero)
- **6a.** Como usuario final, quiero ver mis eventos próximos y pasados con su estado, para saber en qué va cada solicitud. (RF-43 modificado) Requiere: #1
- **6b.** Como usuario final, quiero abrir el detalle de un evento mío, para revisar todo lo que pedí y cómo va. (RF-43.3) Requiere: 6a. **Depende del backend** (hoy no manda nombres de artículos ni de áreas).

## Historia
Como usuario final, quiero ver mis eventos próximos y pasados con su estado, para saber en qué va cada solicitud. (RF-43 modificado)

## Criterios de aceptación
- [ ] Dado que tengo eventos, cuando abro "Mis eventos", entonces veo las pestañas "Próximos (N)" y "Pasados"; en Próximos, el más cercano aparece destacado y los demás en tarjetas claras, cada uno con estado, fecha, nombre, horario y lugar. Pasados son los que ya pasaron su fecha de devolución o están devueltos, cancelados, rechazados, expirados o no recogidos.
- [ ] Dado un evento en cualquier estado, cuando lo veo en la lista, entonces su etiqueta dice Pendiente, En arbitraje, Confirmado, En préstamo, Devuelto, Cancelado, Rechazado, Expirado o No recogido, con color de advertencia (pendiente, en arbitraje), éxito (confirmado, en préstamo), error (cancelado, rechazado, expirado, no recogido) o neutro (devuelto).
- [ ] Dado que no tengo eventos o no se pueden cargar, cuando abro "Mis eventos", entonces veo el estado vacío o, si falló la carga, un aviso con "Reintentar".

## Plan
- Mis eventos con saludo, título, subtítulo "Tu agenda, a un vistazo.", las dos pestañas y las dos tarjetas (destacada y clara).
- Estado: carga, separa en próximos y pasados, ordena (próximos: el más cercano primero; pasados: el más reciente primero) y cuenta los próximos.
- Datos y API: piden todas las páginas de mis solicitudes y las convierten a eventos; las fechas se muestran en la hora del teléfono.
- Sesión: si el token de acceso venció (15 min), se renueva y se repite la petición sin que se note; si ya no se puede renovar, se va al inicio de sesión.

## Fuera de alcance
- Detalle del evento y flecha de la tarjeta (6b).
- Botón "+" y "Añadir evento" (#7).
- Barra superior con campana (#16) y tarjeta de acceso rápido a QR (#14).
- Filtros por estado o fechas (descartados en RF-43.2).
- Guardar los eventos para verlos sin conexión.

## Dependencias del backend
Leído en el código de `ecuishare-web3`; no se ha llamado a este endpoint.
- `GET /solicitudes`: existe. Paginado (hasta 100 por página), sin separar próximos de pasados: lo hace la app.
- `POST /auth/refresh`: existe, la app ya lo usa.
- No hace falta cambiar el backend.
- Por confirmar antes de probar: que la cuenta demo tenga eventos en varios estados.

## Incluido en la historia (eran sugerencias)
- El estado vacío dice "Tu agenda está por empezar", como en el diseño (sin el botón "Añadir evento", que es de la #7).
- Si dos peticiones vencen a la vez, comparten una sola renovación: cada token de refresco sirve una sola vez.
