# Historia #12: cancelar evento o artículos (temporal; se elimina al aprobarla en /pareja)

Estado: **pendiente de aprobación**.

## Historia
Como usuario final, quiero cancelar mi evento completo o algunos artículos indicando el motivo, para liberar lo que ya no necesito. (RF-84) Requiere: 6a, 6b

## Criterios de aceptación
- [ ] Dado que abro el detalle de un evento mío pendiente o confirmado, cuando toco "Cancelar evento", escribo el motivo (obligatorio) y confirmo, entonces el evento queda "Cancelado", sus unidades se liberan y los encargados afectados reciben el aviso.
- [ ] Dado el mismo detalle, cuando elijo cancelar un artículo (indicando cuántas unidades, si es por cantidad), escribo el motivo y confirmo, entonces solo esas unidades se liberan y el evento sigue con lo demás. El espacio no se puede cancelar por separado.
- [ ] Dado que faltan menos horas para la recogida que la antelación mínima de mi institución, cuando voy a confirmar una cancelación, entonces se me advierte que quedará registrada una falta; si confirmo, se cancela y se registra.

## Plan
- El detalle (6b) gana "Cancelar evento" y la opción de cancelar por artículo; ambas piden motivo (hasta 500 caracteres) y confirmación.
- Estado: no deja confirmar sin motivo, bloquea mientras envía y al terminar actualiza detalle y lista.
- Datos y API: envían la cancelación total, o las unidades elegidas; un reintento no cancela dos veces.
- Si el servidor la rechaza, se muestra su aviso y no se pierde el motivo escrito.
- Backend: informar a partir de cuándo la cancelación cuenta como tardía; la app no calcula la antelación con un valor fijo.

## Fuera de alcance
- Cancelar unidades ya entregadas (RF-84.3).
- Cancelar solo el espacio, o cambiarlo.
- Modificar fechas o agregar artículos a un evento registrado.
- Cancelaciones hechas por otros y qué hacer después (#13).
- Consultar las faltas acumuladas.

## Dependencias del backend
Repositorio `mancil-la/ecuishare`; leído en el código, no se ha llamado a ningún endpoint.
- `POST /solicitudes/{id}/cancelaciones`: existe (total o por unidades, motivo, `Idempotency-Key`), libera, avisa a los encargados y registra la falta tardía.
- **Falta:** decir desde cuándo es tardía y si la institución registra faltas.
- **De la 6b (bloquea):** nombres de artículos, cuál es el espacio y cuánto se ha entregado.
- No parece necesitar migración.

## Por decidir
- El servidor rechaza **toda** cancelación si ya pasó la hora de recogida o si ya se entregó alguna unidad. RF-84.3 permitiría cancelar lo no entregado.
  Propuesta: dejarlo como está, ocultar las opciones en esos casos y anotarlo en `docs/012`.
