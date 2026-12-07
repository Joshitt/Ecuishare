# Historia #7a: datos del evento (temporal; se elimina al aprobarla en /pareja)

Estado: **aprobada**, con la sugerencia incluida.

## División de la historia #7 (para el tablero)
- **7a.** Como usuario final, quiero llenar los datos de mi evento y elegir un espacio disponible, para empezar mi solicitud. (RF-37, RF-38) Requiere: #1. **Depende del backend**
- **7b.** Como usuario final, quiero elegir los recursos disponibles (por cantidad o por unidad), revisar el resumen y confirmar, para que mi solicitud quede pendiente de aprobación. (RF-38, RF-68, RF-59) Requiere: 7a
- **7c.** Como usuario final, quiero buscar y filtrar el catálogo (Todos, Equipos, Espacios, Material y por área), para encontrar rápido lo que necesito. (RF-38.4) Requiere: 7b

## Historia
Como usuario final, quiero llenar los datos de mi evento y elegir un espacio disponible, para empezar mi solicitud. (RF-37, RF-38)

## Criterios de aceptación
- [ ] Dado que abro "Añadir evento" desde Mis eventos, cuando lleno nombre, objetivo, justificación, inicio, fin, recogida, devolución y espacio (todos obligatorios), entonces "Continuar" se habilita y me lleva al catálogo.
- [ ] Dado que capturo las fechas, cuando el inicio no es futuro, el fin no es posterior al inicio, la recogida es posterior al inicio o la devolución es anterior al fin, entonces veo el error en la fecha que falla y no puedo continuar.
- [ ] Dado que ya puse recogida y devolución, cuando elijo el espacio, entonces solo veo espacios disponibles en ese intervalo (si no hay ninguno, se me avisa); no se puede escribir otro lugar.

## Plan
- Botón "+" en Mis eventos y formulario en una sola pantalla; las fechas van antes que el espacio. Al volver del catálogo se conservan los datos.
- Estado: valida campos y fechas; si cambian recogida o devolución, el espacio elegido se descarta para volver a comprobarlo.
- Datos y API: piden el catálogo del intervalo y se quedan con los espacios disponibles.
- Backend: cada categoría guarda su tipo (equipo, espacio o material), la web lo captura y el catálogo lo entrega.
- El catálogo de llegada queda como pantalla provisional hasta la 7b.

## Fuera de alcance
- Elegir equipo y material, resumen y confirmar (7b); la solicitud todavía no se envía.
- Buscar y filtrar (7c).
- Lugares fuera del catálogo.
- Campana (#16) y cobertura parcial (#9).

## Dependencias del backend
Repositorio `mancil-la/ecuishare`; leído en el código.
- `GET /articulos?desde&hasta`: existe (hasta 50 por página). **Falta el tipo de categoría (bloquea).**
- **Migración nueva** en categorías (el desarrollador confirmó que tiene permiso, aunque su `CLAUDE.md` la reserva al Arquitecto): anotarlo en la solicitud de integración.
- La pantalla web de categorías debe capturar el tipo, y los datos demo necesitan al menos un espacio.
- `POST /solicitudes` (7b) guarda `lugar` como texto: la app enviará el nombre del espacio y además lo reservará como un renglón.
- Por confirmar: qué archivos de verificación del esquema hay que actualizar junto con la migración.

## Incluido en la historia (era sugerencia)
- Las categorías existentes quedan como "equipo" por omisión; después se marcan los espacios desde la web.
