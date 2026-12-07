# Historia #8: procedencia por área (temporal; se elimina al aprobarla en /pareja)

Estado: **aprobada**, con las sugerencias incluidas.

## Historia
Como usuario final, quiero ver de qué área viene cada artículo de mi solicitud, para saber a dónde ir a recogerlo. (RF-39) Requiere: 7b

## Criterios de aceptación
- [ ] Dado que elegí recursos, cuando veo el resumen antes de confirmar, entonces cada uno indica de qué área viene y, si viene de varias, cuántas unidades pone cada área.
- [ ] Dado que pido por cantidad más de lo que tiene una sola área, cuando veo el resumen, entonces el pedido se completa solo con unidades de otras áreas del recurso con el mismo nombre, usando en toda la solicitud la menor cantidad de áreas posible.

## Plan
- El resumen (pantalla de la 7b) muestra bajo cada recurso su área o áreas con la cantidad de cada una.
- Estado: pide el reparto al abrir el resumen; mientras no lo tenga no deja confirmar, y si falla ofrece "Reintentar".
- Datos y API: envían las fechas y los recursos elegidos y reciben el reparto, sin registrar la solicitud. La app no calcula el reparto.
- Backend: consulta nueva del reparto, que usa la misma regla que el registro.
- Backend: el reparto concentra la solicitud en las menos áreas posibles (agrupar por nombre ya viene de la 7b).

## Fuera de alcance
- Cobertura parcial: si entre todas las áreas no alcanza, se muestra el aviso del servidor (#9).
- Que el usuario elija o cambie el área.
- Ubicación, horario o responsable del área.
- Área en las tarjetas del catálogo.
- Procedencia en el detalle de un evento ya registrado (6b).

## Dependencias del backend
Repositorio `mancil-la/ecuishare`; leído en el código, no se ha llamado a ningún endpoint.
- **Falta (bloquea):** consulta del reparto sin registrar.
- **Cambiar:** hoy el reparto sigue el orden de alta del artículo (no cumple RF-39.3).
- Los datos demo necesitan un mismo recurso en dos áreas (hoy todo está en Laboratorio de Cómputo).
- No parece necesitar migración.

## Ya viene de la 7b
- Tarjeta única por recurso pedido por cantidad, con la suma de todas las áreas.
- Repartir solo entre artículos con el mismo nombre y categoría, y que `POST /solicitudes` permita pedirlo así.

## Incluido en la historia (eran sugerencias)
- El resumen avisa: "El reparto puede cambiar si alguien aparta unidades antes de que confirmes." Las unidades no se retienen hasta confirmar (RF-59).
- Los nombres de recurso se comparan sin distinguir mayúsculas ni espacios sobrantes (se implementa en la 7b).
