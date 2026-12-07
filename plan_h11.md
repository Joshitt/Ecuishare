# Historia #11: agregar el evento al calendario (temporal; se elimina al aprobarla en /pareja)

Estado: **pospuesta** por el desarrollador (06/12/2026): no es crucial. Propuesta sin aprobar; revisarla antes de programar.

## Historia
Como usuario final, quiero agregar mi evento a mi calendario al confirmarlo, para tener presentes la recogida y la devolución. (RF-41) Requiere: 7b

## Criterios de aceptación
- [ ] Dado que confirmé mi solicitud, cuando regreso a "Mis eventos", entonces una ventana me dice que quedó pendiente de aprobación y me ofrece "Agregar a mi calendario" o "Ahora no".
- [ ] Dado que elijo "Agregar a mi calendario", cuando se abre mi calendario, entonces puedo guardar un evento que va de la recogida a la devolución, con nombre, lugar, responsable, lista de equipo y las horas del evento; se importa bien en Google Calendar y en Outlook.
- [ ] Dado que se registra una solicitud, cuando el Encargado de Área recibe el correo de aviso, entonces trae adjunto el archivo de calendario de esa solicitud.

## Plan
- La ventana sustituye al aviso breve de la 7b.
- Estado: mientras se obtiene el archivo bloquea el botón; si falla, avisa y permite reintentar. La solicitud ya está registrada pase lo que pase.
- Datos y API: descargan el archivo con la sesión y se lo entregan al teléfono para que lo abra el calendario.
- Backend: genera el archivo con lo realmente apartado (no lo faltante) y el responsable es quien solicita.
- Backend: adjunta al correo de cada encargado un archivo con el equipo **solo de su área**.

## Fuera de alcance
- Ofrecerlo después desde la lista o el detalle del evento.
- Actualizar o borrar la entrada del calendario si se rechaza, cancela o cambia.
- Recordatorios automáticos (RF-42, #16 y #17).
- Escribir directamente en el calendario del teléfono.

## Dependencias del backend
Repositorio `mancil-la/ecuishare`; leído en el código, no se ha llamado a ningún endpoint.
- **Falta (bloquea):** `GET /solicitudes/{id}/calendario.ics` existe pero responde 503, y no hay generador del archivo. Una prueba suya espera el 503 y habrá que actualizarla.
- **Falta:** el correo de avisos no admite adjuntos.
- No hace falta migración.

## Riesgos
- Algunas apps de calendario en Android no abren archivos .ics: probarlo en el teléfono **antes** de dar la historia por buena.
- La app necesita al menos un paquete nuevo para abrir el archivo; se pide permiso al programar.

## Sugerencias (tú decides)
- Poner "(pendiente de aprobación)" en el título de la entrada, porque se agrega antes de que el encargado apruebe y podría rechazarse.
