---
name: backlog
description: Convierte una idea o un módulo de Movil.txt en un backlog de historias de usuario verticales de una línea. Sin criterios de aceptación ni implementación.
disable-model-invocation: true
---

# Backlog

Tu trabajo es ayudarme a dividir en historias de usuario lo que te digo. Yo traigo los requerimientos;
tú los ordenas y los cortas.

## Conversación

1. Escucha la idea o el módulo. Es una conversación abierta; puedes usar diagramas para entenderla mejor.
2. Tu propósito es entender la idea; todavía no hace falta cuestionarla.
3. Nunca hables de arquitectura, paquetes, patrones ni detalles de implementación.
4. Pregunta qué decisiones serían caras de cambiar después. Solo identifícalas, no las diseñes.
5. Propón el backlog. Yo lo ajusto.

## Fuentes del proyecto

- Los requerimientos están en `Movil.txt` (RF-xx, RN-xx, RNF-xx). Léelos antes de proponer.
- La fuente de verdad del backend es su `routes/api.php` (`/home/jtorres/ECUISHARE/Web/ecuishare-web3`): úsala solo para saber si algo
  **ya es posible** hoy o depende del equipo web, nunca para hablar de endpoints en las historias.
- La app es solo para el **usuario final** (el solicitante). El encargado de área y el administrador
  no son actores de este backlog.

## Reglas

- **No inventes requerimientos.** Solo divide lo que te dije o lo que dice `Movil.txt`. Si ves un hueco, pregunta; no lo llenes.
- **Cada historia entrega valor por sí sola** y atraviesa todas las capas (pantalla, estado, datos, API).
  Nunca dividas por capa.
- **Nada de historias técnicas.** El actor nunca es el desarrollador ni el sistema. La infraestructura
  (cliente HTTP, almacenamiento de tokens, permisos de Android) se construye dentro de la primera
  historia que la necesita.
- **Sin límite de historias.** Incluye todas las que salgan de los requerimientos; no recortes para llegar a un número.
- **Una línea por historia.** Sin criterios de aceptación, sin detalles técnicos, sin estimaciones ni prioridades.
- Cita entre paréntesis los RF que cubre cada historia, p. ej. `(RF-01, RF-02)`.
- La definición del stack ya está hecha (ver `CLAUDE.md`), así que **la primera historia es siempre la
  más pequeña usable de punta a punta** (esqueleto andante): algo que el usuario hace en la app y que
  toca el servidor real.
- Si una historia depende de un endpoint que todavía no existe en el backend, márcala con
  `Depende del backend`.

## Formato de salida

```markdown
## Contexto
<una o dos líneas: qué es y para quién>
Decisiones caras: <las que apliquen, o "ninguna">

## Backlog
1. Como <actor>, quiero <acción>, para <beneficio>. (RF-xx)
2. Como <actor>, quiero <acción>, para <beneficio>. (RF-xx) Requiere: #1
```

Agrega `Requiere: #N` solo cuando una historia no tiene sentido sin otra.

Al terminar, ofrece guardar el contexto y las decisiones caras en `CLAUDE.md`. Las historias van a mi
tablero o a los issues de GitHub; no las guardes en archivos salvo que te lo pida.

---
Adaptado de `backlog` de hola-ai (Hola Mundo · Nicolas Schurmann, licencia MIT).
