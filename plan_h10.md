# Historia #10: solicitar por prioridad (temporal; se elimina al aprobarla en /pareja)

Estado: **aprobada**, con las sugerencias incluidas.

## Historia
Como usuario final, quiero ver, marcados aparte, los recursos que tiene alguien de nivel inferior, para poder solicitarlos por prioridad. (RF-64, RF-92) Requiere: 7a, 7b

## Decisiones tomadas
- Rige la ERS: desplazamiento automático al confirmar, sin justificación ni arbitraje.
- D-05: si la solicitud que desplazó se rechaza o expira, **no se restituye** al desplazado.
- Aplica también a los espacios (RN-12).
- El "+" llega hasta libres + por prioridad (amplía lo acordado en la #9).

## Criterios de aceptación
- [ ] Dado que alguien de nivel inferior tiene retenido o reservado un recurso o espacio en mi intervalo, cuando veo el catálogo o la lista de espacios, entonces aparece como "por prioridad", distinto de los libres y sin decir quién lo tiene; lo de niveles iguales o superiores no aparece.
- [ ] Dado que elegí algo "por prioridad", cuando confirmo, entonces mi solicitud queda pendiente como cualquier otra, las unidades se le liberan al otro sin que nadie intervenga y esa persona recibe el aviso.

## Plan
- Tarjetas y lista de espacios muestran la marca "por prioridad"; en las de cantidad se separan "N disponibles" y "M por prioridad", y el "+" llega hasta la suma.
- Estado y datos: la app solo muestra lo que el servidor le dice que puede pedir; no conoce niveles ni a quién desplaza.
- Se usan primero las unidades libres; solo se desplaza lo que haga falta.
- Backend (consulta): el catálogo informa cuánto es solicitable por prioridad según el nivel de quien pregunta.
- Backend (registro): al confirmar, desplaza primero al de nivel más bajo y, entre iguales, al más reciente.

## Fuera de alcance
- Qué hace la persona desplazada (#13) y ver el aviso en la app (#16).
- Unidades ya entregadas (D-06 sigue sin decidir: no se desplazan).
- Prioridad entre personas del mismo nivel: gana quien llegó primero (RN-02).
- Arbitraje del Administrador.
- Eventos creados por el Encargado de Área (D-04 sin decidir).

## Dependencias del backend
Repositorio `mancil-la/ecuishare`; leído en el código, no se ha llamado a ningún endpoint. Es el cambio de backend más grande hasta ahora.
- **Falta (bloquea):** el catálogo no dice qué se puede pedir por prioridad.
- **Cambiar (bloquea):** `POST /solicitudes` no desplaza. La lógica de ceder unidades, bitácora y aviso ya existe en el servicio de prioridad.
- Ese servicio hoy solo desplaza lo **aprobado**; hay que incluir lo **pendiente**.
- Su ruta (`/arbitrajes`) y el arbitraje entre mismo nivel quedan sin uso desde la app; no se borran porque la web puede usarlos.
- Los datos demo necesitan dos usuarios finales de niveles distintos (el 1 es el más alto).
- No parece necesitar migración.

## Incluido en la historia (eran sugerencias)
- Si la solicitud incluye algo "por prioridad", el resumen pide confirmación antes de enviar: "Se le quitarán unidades a otra persona". No se puede deshacer (D-05).
- El backend se entrega en dos solicitudes de integración (consulta y registro), cada una de menos de 400 líneas.
