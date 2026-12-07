# Historia #7b: elegir recursos y confirmar (temporal; se elimina al aprobarla en /pareja)

Estado: **aprobada**, con la sugerencia incluida.

## Historia
Como usuario final, quiero elegir los recursos disponibles (por cantidad o por unidad), revisar el resumen y confirmar, para que mi solicitud quede pendiente de aprobación. (RF-38, RF-68, RF-59) Requiere: 7a, 6a

## Criterios de aceptación
- [ ] Dado que llegué al catálogo con los datos de mi evento, cuando lo veo, entonces aparecen solo el equipo y material disponibles entre la recogida y la devolución: los de cantidad en una tarjeta por recurso donde indico cuántos quiero (sin pasar de los libres), y los de unidad en una tarjeta por unidad, con su número de inventario, sus características y una casilla.
- [ ] Dado que elegí recursos (o ninguno, si solo quiero el espacio), cuando toco "Continuar", entonces veo el resumen con los datos del evento, el espacio y lo elegido con sus cantidades, y puedo regresar a cambiarlo sin perder nada.
- [ ] Dado que estoy en el resumen, cuando confirmo, entonces regreso a "Mis eventos" con un aviso de que quedó pendiente de aprobación, el evento aparece como "Pendiente" y esas unidades dejan de estar disponibles para otros en ese intervalo.

## Plan
- Catálogo (sustituye la pantalla provisional de la 7a): tarjetas por cantidad o por unidad; al tocar una se muestran completas sus características. Después, la pantalla de resumen.
- Estado: guarda lo elegido mientras se va y viene entre formulario, catálogo y resumen; si cambian recogida o devolución, se vuelve a comprobar.
- Datos y API: piden todo el catálogo del intervalo y, al confirmar, envían la solicitud con el espacio y lo elegido.
- Al confirmar se bloquea el botón y un reintento no crea una segunda solicitud. Si ya no hay disponibilidad o el servidor rechaza, se muestra su aviso y no se pierde lo capturado.
- Backend: el catálogo entrega las características y agrupa por nombre lo que se pide por cantidad; el registro acepta pedirlo así y lo reparte entre áreas. Los nombres se comparan sin distinguir mayúsculas ni espacios sobrantes. Cada recurso agrupado indica además en qué áreas hay unidades (lo usa la 7c).

## Fuera de alcance
- Buscar y filtrar (7c).
- "Recursos destacados" y "Ver todo": ningún documento dice cuáles son; se muestra la lista completa.
- Pantalla de detalle del recurso.
- Más espacios además del elegido en el formulario.
- Área de procedencia (#8), cobertura parcial (#9), prioridad (#10), calendario (#11) y campana (#16).
- Guardar la solicitud como borrador.

## Dependencias del backend
Repositorio `mancil-la/ecuishare`; leído en el código, no se ha llamado a ningún endpoint.
- `GET /articulos`: existe. **Falta (bloquea):** características y agrupación por nombre. El tipo equipo/espacio/material llega con la 7a.
- `POST /solicitudes`: existe, exige `Idempotency-Key` y la deja pendiente. **Cambiar:** hoy el renglón solo dice categoría o un artículo fijo.
- La cuenta necesita nivel asignado y no estar bloqueada; el servidor lo rechaza.
- Por confirmar: que los espacios estén en categorías "por unidad".
- Los datos demo necesitan características en las unidades.

## Incluido en la historia (era sugerencia)
- Las tarjetas por cantidad muestran "N disponibles".

## Confirmado por el desarrollador
- Se puede solicitar solo el espacio, sin equipo ni material.
