# Historia #6b: detalle de un evento (temporal; se elimina al aprobarla en /pareja)

Estado: **implementada**; falta la revisión del desarrollador.

## Historia
Como usuario final, quiero abrir el detalle de un evento mío, para revisar todo lo que pedí y cómo va. (RF-43.3) Requiere: 6a

## Criterios de aceptación
- [ ] Dado que estoy en "Mis eventos", cuando toco un evento, entonces veo su detalle (nombre, estado, objetivo, justificación, lugar, horario, recogida y devolución) y puedo volver a la lista.
- [ ] Dado el detalle, cuando reviso lo que pedí, entonces veo, por cada área, su nombre, el estado de su parte (y el motivo si la rechazó) y cada artículo con sus unidades y cómo van (por aprobar, reservado, en préstamo, devuelto, cancelado, no entregado…), distinguiendo cuál es el espacio.
- [ ] Dado que el detalle no se puede cargar, cuando lo abro, entonces veo un aviso con "Reintentar"; si la sesión ya no se puede renovar, voy al inicio de sesión.

## Plan
- Las tarjetas de Mis eventos ganan la flecha y abren una pantalla de detalle con barra superior y botón de volver.
- Estado: carga el evento por su identificador, permite reintentar y distingue error, función no disponible y sesión vencida.
- Datos: convierten la solicitud en evento, áreas y artículos; las unidades de un registro sustituido se cuentan una sola vez.
- API: la consulta de una solicitud propia entrega además el nombre del área y del artículo, si es el espacio, lo entregado y a qué registro sustituye.
- La lista no cambia.

## Fuera de alcance
- Cancelar el evento o artículos (#12).
- QR de entrega y devolución (#14 y siguientes).
- Mensajes, calendario y comprobantes.
- Actualizar el detalle solo, o verlo sin conexión.

## Dependencias del backend
- `GET /solicitudes/{id}`: existe. **Se amplía** (solo campos nuevos, solo para el usuario final): `partes[].area` y, en cada ocupación, `articulo`, `es_espacio`, `cantidad_entregada` y `sustituye_a_id`.
- No necesita migración.
- Mientras el servidor no tenga el cambio, el detalle dice "Esta función no está disponible por ahora."

## Preguntas que habría hecho (y la respuesta elegida)
- **¿Qué muestra el detalle, si no hay diseño?** Los datos del evento y, por área, sus artículos; con los componentes que ya existen.
- **¿Se agrupa por área o por artículo?** Por área: es quien aprueba, rechaza y entrega.
- **Tras una cancelación o devolución parcial, ¿se ve lo anterior?** Sí: una línea por situación con sus unidades (p. ej. 2 reservadas y 1 cancelada), sin repetir unidades.
- **¿Se muestran el motivo de exclusión en la entrega, el historial de fechas o el plazo de retención?** No; ningún criterio lo pide.
- **¿Qué ve un servidor sin los campos nuevos?** "No disponible", en lugar de un detalle con nombres vacíos.
- **¿Y un evento sin lugar o sin justificación (el servidor los permite)?** Se omite ese dato.
