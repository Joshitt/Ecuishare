# Historia #13: decidir cuando me quitan unidades (temporal; se elimina al aprobarla en /pareja)

Estado: **implementada para revisión**; el plan no tuvo aprobación previa.

## Historia
Como usuario final, quiero decidir qué hacer cuando me cancelan o desplazan unidades (continuar o cancelar), para no quedarme sin lo que necesito. (RF-47) Requiere: 6a, 6b, 12

La opción "buscar un sustituto" (RF-93) queda **bloqueada** y fuera de esta entrega (ver abajo).

## Decisiones tomadas
Preguntas que habría hecho, respondidas con la opción más simple.
- ¿Qué cuenta como "me cancelan o desplazan"? Toda cancelación que no hice yo (Administrador, desplazamiento o arbitraje). El rechazo de un área, la expiración y lo excluido en la entrega no.
- ¿Hasta cuándo se puede decidir? Hasta que empieza el evento (RF-47.4), mientras siga pendiente o confirmado.
- ¿Y si me quitan todo? El servidor ya deja el evento "Cancelado": no hay nada que decidir.
- ¿Dónde se pregunta? En el detalle del evento. Mis eventos no cambia y el aviso llega con la #16.
- ¿"Cancelar el evento" pide motivo? Sí: es la misma cancelación de la #12, con su advertencia de falta.
- ¿"Continuar" se guarda en el servidor? Sí, para no volver a preguntar ni en otro teléfono.

## Criterios de aceptación
- [ ] Dado que el Administrador me canceló unidades o me las desplazaron y mi evento sigue con otras, cuando abro su detalle antes de que empiece, entonces veo el motivo y elijo entre continuar con lo demás o cancelar el evento.
- [ ] Dado ese aviso, cuando elijo continuar, entonces el evento queda igual y no se me vuelve a preguntar.
- [ ] Dado ese aviso, cuando elijo cancelar el evento, escribo el motivo y confirmo, entonces se libera todo lo que quedaba.

## Plan
- El detalle muestra una tarjeta con el motivo, las dos opciones y qué pasa si no se responde.
- Estado: "continuar" bloquea mientras envía, un reintento no se registra dos veces y al terminar recarga el detalle.
- "Cancelar el evento" reutiliza la hoja de la #12.
- Backend: el detalle informa qué cambios faltan por decidir y se agrega la forma de responder "continuar". Usa las columnas de decisión que ya existen.
- Backend: al cancelar todo el evento, los cambios sin decidir quedan anotados como "cancelar".

## Fuera de alcance
- Buscar, proponer o aceptar un sustituto (RF-93).
- Decidir sobre un evento que ya quedó cancelado por completo.
- Avisos en la campana y push (#16, #17).
- Mostrar en la web la decisión del solicitante.

## Dependencias del backend
Repositorio `mancil-la/ecuishare`. Sin migraciones.
- **Se agrega:** `por_decidir` en `GET /solicitudes/{id}` y `POST /solicitudes/{id}/continuar`.
- `POST /solicitudes/{id}/cancelaciones`: ya existe.

## Bloqueado: buscar un sustituto (RF-93)
- No existe nada en el servidor, salvo el valor `buscar_sustituto` y la columna `sustituye_a_id`.
- Aceptar un sustituto debe retener y pasar por aprobación (RF-59, RF-61), pero cada área tiene una sola parte por evento. Si esa parte ya está aprobada, el servidor no admite volver a aprobar ni expirar unidades nuevas dentro de ella.
- Hace falta que el dueño del backend decida cómo se aprueba lo agregado a un evento ya resuelto.

## Por decidir
- Cancelar el evento porque otro me quitó unidades registra falta si ya es tardío (regla actual de la #12). RF-47 no dice si debería exentarse.
