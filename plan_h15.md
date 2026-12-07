# Historia #15: devolver el equipo por QR (temporal; se elimina al aprobarla en /pareja)

Estado: **borrador**; falta contrastarlo con el controlador del backend antes de programar.

## Historia
Como usuario final, quiero escanear el QR de devolución, para liberarme de la responsabilidad del equipo. (RF-19 modificado, RNF-14) Requiere: #14

## Criterios de aceptación
- [ ] Dado que escaneo un QR de devolución vigente y mío, cuando se reconoce, entonces veo lo que devuelvo, con la condición de cada artículo y su nota, y un botón para confirmar.
- [ ] Dado que reviso la lista, cuando confirmo, entonces se me avisa que quedó registrada; sin red, queda pendiente y se reintenta sin registrarse dos veces.

## Plan
- Reutiliza la pestaña, la lectura, la confirmación y la cola de la #14.
- La pantalla de la lista distingue entrega de devolución por el tipo que responde el servidor.
- En devolución muestra la condición (bien, dañado, no devuelto) y la nota.

## Fuera de alcance
- Registrar o discutir incidencias.
- Comprobantes y avisos (#16, #17).

## Dependencias del backend
- Los mismos `POST /qr/validar` y `POST /qr/aceptar`.
- Por confirmar: que `validar` entregue condición y nota por artículo.
