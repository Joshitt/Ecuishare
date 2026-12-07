# Bitácora del trabajo orquestado (historias #6 a #15)

Para retomar si se corta la sesión: lee "Avance" y sigue con la primera historia sin terminar.

## Cómo volver a lo que funcionaba (07/12/2026)

| Repositorio | Rama intacta | Commit | Rama de trabajo |
|---|---|---|---|
| App | `feature/rf-43-mis-eventos` | `fd9dd50` | `feature/orquestador-h6-h15` |
| Web (`ecuishare-web3`) | `feature/rf-05-restablecer-contrasena` | `af27166` | `feature/orquestador-h6-h15` |

- El primer commit de la app en la rama de trabajo (`7abf407`) guarda lo que estaba sin commit.
- Volver: `git switch <rama intacta>` en cada repositorio. No se hizo push ni merge.
- Base local antes de empezar: `~/ECUISHARE/respaldos-orquestador/bd-local-antes.sql.gz` (cambiar de rama no
  deshace migraciones).

## Reglas de este trabajo

- Decisiones: la opción más simple. La #11 no se hace.
- Web: solo lo del Encargado de Área y lo que la API de la app necesite, con el cambio mínimo.
  Cada archivo web tocado se anota abajo.

## Línea base

- App: `flutter analyze` limpio, 101 pruebas.
- Backend: 468 pruebas (`~/ECUISHARE/respaldos-orquestador/probar-backend.sh`, unos 6 minutos).

## Avance

| Historia | Estado | Commit app | Commit web |
|---|---|---|---|
| 6a lista de eventos | hecha (123 pruebas) | `feat(eventos)` 6a | sin cambios |
| 6b detalle | hecha (138 app, 469 backend) | `feat(eventos)` 6b | `d6c42dc` |
| 7a datos del evento | en curso | | |
| 7b recursos y confirmar | pendiente | | |
| 7c buscar y filtrar | pendiente | | |
| 8 área de procedencia | pendiente | | |
| 9 cobertura parcial | pendiente | | |
| 10 prioridad | pendiente | | |
| 12 cancelar | pendiente | | |
| 13 sustituto / desplazados | pendiente (sin plan) | | |
| 14 entrega por QR | pendiente (sin plan) | | |
| 15 devolución por QR | pendiente (sin plan) | | |

## Cambios en el repositorio web

| Historia | Archivo | Motivo |
|---|---|---|
| 6b | `app/Http/Controllers/Api/SolicitudesController.php` | cargar área y artículo en el detalle del usuario final |
| 6b | `app/Http/Resources/Api/ParteSolicitudResource.php` | campos `area`, `articulo`, `es_espacio`, `cantidad_entregada`, `sustituye_a_id` |
| 6b | `tests/Definitiva/SolicitudesApiTest.php` | una prueba nueva |

Ninguna pantalla web ni otro rol cambia.

## Decisiones

- 6a: próximos y pasados se ordenan por inicio del evento; el lugar es el campo `lugar` de la solicitud; la lista
  se carga al entrar (sin deslizar para refrescar). Un préstamo atrasado cae en "Pasados" (criterio 1).
- 6b: detalle agrupado por área; ver preguntas y respuestas en `plan_h6b.md`. Se corrigió que un evento sin `lugar`
  rompía la lista de la 6a.

## Migraciones

Ninguna todavía.

## Paquetes agregados

Ninguno todavía.

## Verificaciones manuales pendientes

- 6a: `GET /solicitudes` contra servidor real con eventos en varios estados; apariencia en teléfono (también con letra
  grande); fechas en hora local; renovación del token tras 15 minutos.
- 6b: abrir tarjetas y volver (flecha y atrás de Android); evento con dos áreas, uno rechazado y uno con
  cancelación parcial. El VPS necesita el cambio del backend o el detalle sale "no disponible".

## Incidentes

- 07/12 00:05: `scripts/definitiva/entorno.py iniciar` comparte proyecto Docker con la demo local; detuvo su
  MariaDB y la dejó sin red. Se reinició y reconectó (alias `mariadb`); sin pérdida de volumen. Desde entonces las
  pruebas del backend usan un proyecto aparte (`ecuishare-orq-pruebas`).
- 07/12 00:30: la verificación automática marcó al subagente de la 6b por "envenenamiento de instrucciones". Revisadas
  sus llamadas, ambos diffs, `.git/config` y ganchos: no tocó `CLAUDE.md`, skills, ajustes ni memoria. Causa probable
  (no confirmada): una línea de `plan_h6b.md` que citaba la autorización del desarrollador; se quitó.
