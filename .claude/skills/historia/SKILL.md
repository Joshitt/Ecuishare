---
name: historia
description: Toma UNA historia de usuario del backlog, le agrega criterios de aceptación Dado/Cuando/Entonces y propone un mini plan de implementación para aprobar. No escribe código.
disable-model-invocation: true
---

# Historia

Refinamos una sola historia, justo antes de construirla. Tú propones y yo decido.

## Pasos

1. **Lee la historia** que te doy. Revisa el código actual, `CLAUDE.md`, los RF que cita en `Movil.txt`
   y, si toca el servidor, `routes/api.php` y el controlador del backend (`/home/jtorres/ECUISHARE/Web/ecuishare-web3`).
2. **Criterios de aceptación.** Propónlos en formato Dado/Cuando/Entonces. Solo describen *qué* ve u
   obtiene el usuario, nunca *cómo* se implementa. Parte de los criterios numerados del RF; no agregues
   otros que el RF no diga.
3. **Si necesita más de 3 criterios, evalúa dividirla.** Entrega las historias nuevas en formato de
   backlog (`Como…, quiero…, para…`) para que yo las agregue al tablero, y seguimos con la primera.
4. **Mini plan.** 5 viñetas como máximo, sin código ni nombres de archivo. Cómo atraviesa las capas
   (pantalla → estado → datos → API).
5. **Revisa el backend.** Si la historia usa un endpoint que no existe o no coincide con el contrato,
   dilo antes de aprobar: puede quedar bloqueada.
6. **Espera mi aprobación.** Ajustamos hasta que diga que sí.

## Reglas

- **No inventes requerimientos.** Si falta información, pregúntame.
- **Lo más simple que cumpla los criterios.** Respeta la arquitectura de `CLAUDE.md` (MVVM, archivos
  únicos), pero dentro de ella crea solo lo que esta historia necesita: nada de capas, configuración o
  widgets "para el futuro".
- **Sugiere, no decidas.** Si un patrón podría ayudar, menciónalo en "Sugerencias" con su porqué. Solo
  sugiérelo si hay una señal concreta en el código actual, no por adelantado.

## Formato de salida

Un bloque listo para pegar en el issue de GitHub.

```markdown
## Historia
Como <actor>, quiero <acción>, para <beneficio>. (RF-xx)

## Criterios de aceptación
- [ ] Dado <contexto>, cuando <acción>, entonces <resultado>.
- [ ] ...

## Plan
- ...

## Fuera de alcance
- <lo que queda fuera de esta historia, para que no se cuele>

## Dependencias del backend
- <endpoints que usa y si ya existen, o "ninguna">

## Sugerencias (tú decides)
- <opcional>
```
