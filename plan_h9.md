# Historia #9: cobertura parcial (temporal; se elimina al aprobarla en /pareja)

Estado: **aprobada**, con la sugerencia ajustada. El "+" nunca pasa de lo libre (decisión del desarrollador).

## Historia
Como usuario final, quiero ver cuánto se cubre de lo que pedí cuando no hay suficiente y elegir entre continuar o cancelar, para no llevarme sorpresas. (RF-67) Requiere: 7b, 8

## Criterios de aceptación
- [ ] Dado que alguien apartó unidades después de que las elegí, cuando veo el resumen, entonces cada recurso incompleto muestra lo cubierto sobre lo pedido (p. ej. "Mesas: 4 de 5") y solo puedo elegir entre "Continuar con lo disponible" y "Cancelar solicitud".
- [ ] Dado que hay faltante, cuando elijo continuar, entonces la solicitud queda pendiente con las unidades disponibles y registra lo que faltó; cuando elijo cancelar y lo confirmo, entonces no se envía nada, se borra lo capturado y regreso a "Mis eventos".
- [ ] Dado que el espacio del evento ya no está disponible, cuando veo el resumen, entonces se me avisa y no puedo continuar sin elegir otro (lo demás se conserva).

## Plan
- El "+" sigue limitado a lo libre (como en la 7b): el faltante solo aparece si la disponibilidad bajó después de elegir. La #10 amplía el límite a libres + por prioridad.
- El resumen muestra el faltante y cambia el botón de confirmar por las dos opciones; "Cancelar solicitud" pide confirmación.
- Estado y datos: el reparto que ya pide el resumen (#8) trae lo cubierto y lo pedido; al continuar se envía lo que el usuario aceptó.
- Si al confirmar hay todavía menos de lo aceptado, no se registra: se actualiza el resumen para que decida de nuevo.
- Backend: la consulta del reparto informa el faltante en lugar de fallar, y el registro acepta una cobertura parcial solo cuando el usuario la aceptó.

## Fuera de alcance
- Pedir recursos sin ninguna unidad libre: el catálogo no los muestra (RF-38.2).
- Solicitar por prioridad lo que tiene otro (#10).
- Completar el faltante después o recibir aviso cuando se libere.
- Mostrar el faltante en el detalle de un evento ya registrado (6b).
- Mostrar el faltante al encargado en la web.

## Dependencias del backend
Repositorio `mancil-la/ecuishare`; leído en el código, no se ha llamado a ningún endpoint.
- **Cambiar (bloquea):** hoy el registro rechaza la solicitud completa si no alcanza.
- Ya existe dónde guardar el faltante: cada renglón tiene cantidad solicitada y cubierta. No hace falta migración.
- Limitación: el renglón es **por categoría**; si pides dos recursos de la misma, queda registrado el faltante de la categoría, no de cada recurso.
- Por confirmar: que el encargado pueda aprobar y entregar una solicitud con faltante.
- Para probarlo, otra cuenta debe apartar unidades entre que se eligen y se confirman.

## Incluido en la historia (era sugerencia, ajustada)
- Si al volver al catálogo quedan menos unidades libres que las elegidas, la tarjeta avisa ("Pides 5, hay 4") y el "+" queda deshabilitado.
