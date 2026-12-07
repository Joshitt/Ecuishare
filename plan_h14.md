# Historia #14: recibir el equipo por QR (temporal; se elimina al aprobarla en /pareja)

Estado: **borrador**; falta contrastarlo con el controlador del backend antes de programar.

## Historia
Como usuario final, quiero escanear el QR de entrega, revisar la lista con los artículos excluidos y su motivo, y confirmar, aun con mala señal, para quedar responsable solo de lo que me entregaron. (RF-13 modificado, RF-14, RF-15, RNF-06, RNF-14) Requiere: #1

## Criterios de aceptación
- [ ] Dado que estoy en la pestaña QR, cuando escaneo un QR de entrega vigente y mío, entonces veo la lista de lo que recibo, con los excluidos marcados y su motivo, y un botón para confirmar.
- [ ] Dado que reviso la lista, cuando confirmo, entonces se me avisa que quedó registrada y las unidades entregadas pasan a "En préstamo"; si el código no es válido o venció, veo "Este código no es válido" y puedo volver a escanear.
- [ ] Dado que no hay red al escanear o al confirmar, cuando sucede, entonces la operación queda guardada como pendiente y se reintenta sin que se registre dos veces.

## Plan
- Pestaña QR según `Movil.txt`: visor, marco, linterna y aviso de permiso denegado con "Abrir ajustes". Después del escaneo, pantalla con la lista.
- Estado: valida el código, muestra la lista y envía la aceptación con una clave que se repite en cada reintento.
- Datos y API: validar y aceptar el código. El código nunca va en la URL ni en registros.
- Cola: un solo pendiente, en el almacén cifrado; se reintenta al volver a la app y con "Reintentar".
- Paquete nuevo para la cámara (indispensable); permisos de cámara en Android e iOS.

## Preguntas que habría hecho (y la respuesta elegida)
- **¿Qué pasa si el QR vence mientras está pendiente?** Se descarta y se pide escanear uno nuevo.
- **¿Se detecta sola la vuelta de la red?** No; se reintenta al volver a la app o con el botón, sin otro paquete.
- **¿Se puede confirmar sin haber visto la lista?** No: sin red al escanear, primero se muestra la lista cuando vuelva.

## Fuera de alcance
- Devolución (#15), comprobantes y avisos (#16, #17).
- Elegir el área antes de escanear (RF-13.1 modificado).

## Dependencias del backend
- `POST /qr/validar` y `POST /qr/aceptar`: existen.
- Por confirmar: que la lista de `validar` traiga nombres, excluidos y motivo; si no, ampliar la respuesta.
- El encargado genera el QR en `/area/entregas`.
